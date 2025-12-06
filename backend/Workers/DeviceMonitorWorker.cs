using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using backend.Services;
using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

namespace backend.Workers
{
    public class DeviceMonitorWorker : BackgroundService
    {
        private readonly ILogger<DeviceMonitorWorker> _logger;
        private readonly FirestoreService _firestoreService;
        private double _currentOutsideTemp = 25.0; // Start at 25°C
        private Random _random = new Random();

        public DeviceMonitorWorker(ILogger<DeviceMonitorWorker> logger)
        {
            _logger = logger;
            _firestoreService = new FirestoreService(new LoggerFactory().CreateLogger<FirestoreService>());
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            _logger.LogInformation("Device Monitor Worker running.");
            
            // Start listening for real-time updates
           try 
           {
                await _firestoreService.ListenForDeviceUpdates(async (deviceId, data) =>
                {
                    // This callback runs whenever a device is added or modified in Firestore
                    if (data.TryGetValue("deviceType", out object? typeObj) && typeObj is string type && type == "Air Conditioner")
                    {
                         string name = data.ContainsKey("name") ? data["name"].ToString() : "Unknown AC";
                         bool isActive = data.ContainsKey("isActive") && (bool)data["isActive"];
                         
                         var settings = data.ContainsKey("settings") ? data["settings"] as Dictionary<string, object> : null;
                         string mode = "unknown";
                         double temp = 0;

                         if (settings != null)
                         {
                             // Firestore stores numbers as long or double, be careful with casting
                             mode = settings.ContainsKey("mode") ? settings["mode"].ToString() : "unknown";
                             if (settings.ContainsKey("targetTemp"))
                             {
                                 try { temp = Convert.ToDouble(settings["targetTemp"]); } catch {}
                             }
                         }

                         _logger.LogInformation($"[Device Update] AC '{name}' ({deviceId}) | Power: {(isActive ? "ON" : "OFF")} | Mode: {mode} | Temp: {temp}");
                    }
                });
           }
           catch (Exception ex)
           {
               _logger.LogError(ex, "Error in Firestore Listener");
           }

            while (!stoppingToken.IsCancellationRequested)
            {
               // Simulation Loop
               try 
               {
                   // Simulate outside temperature changes (slow drift)
                   // Change by +/- 0.1 to 0.3°C per cycle, bounded between 15-35°C
                   double tempChange = (_random.NextDouble() * 0.4) - 0.2; // -0.2 to +0.2
                   _currentOutsideTemp += tempChange;
                   
                   // Keep within realistic bounds
                   if (_currentOutsideTemp < 15.0) _currentOutsideTemp = 15.0;
                   if (_currentOutsideTemp > 35.0) _currentOutsideTemp = 35.0;
                   
                   _logger.LogInformation($"[Outside Temp] Current outside temperature: {_currentOutsideTemp:F1}°C");
                   
                   // Fetch all devices (Prototype approach)
                   var snapshot = await _firestoreService.GetAllDevices(); // Need to implement this in FirestoreService
                   foreach (var docData in snapshot)
                   {
                     // Check if AC (process both active and inactive to allow temperature drift)
                        if (docData.TryGetValue("deviceType", out object? typeObj) && typeObj?.ToString() == "Air Conditioner")
                        {
                            // Get isActive status
                            bool isActive = docData.TryGetValue("isActive", out object? activeObj) && activeObj is bool active && active;
                            var settings = docData.ContainsKey("settings") ? docData["settings"] as Dictionary<string, object> : new Dictionary<string, object>();
                            if (settings == null) continue;

                            double targetTemp = settings.ContainsKey("targetTemp") ? Convert.ToDouble(settings["targetTemp"]) : 24.0;
                            double currentTemp = settings.ContainsKey("currentTemp") ? Convert.ToDouble(settings["currentTemp"]) : 22.0;
                            double outsideTemp = _currentOutsideTemp; // Use simulated outside temperature
                            string mode = settings.ContainsKey("mode") ? settings["mode"].ToString() ?? "cooling" : "cooling";
                            string originalMode = mode;

                            // Auto Mode Logic
                            if (mode == "auto")
                            {
                                // If outside is hot > 25, cool. Else heat.
                                // Or better: If current inside temp > target + 2 -> Cool. If current < target - 2 -> Heat.
                                // User asked: "detects temp from weather app and change ac temp to keep target"
                                // Let's interpret: If outside is HOT, we set mode=Cooling.
                                if (outsideTemp > 22) 
                                {
                                     // It's hot outside, so we should cool to match target
                                     // We don't change the mode string to 'cooling' permanently or UI toggles back?
                                     // Let's keep mode='auto' in DB, but physics behaves like cooling.
                                } 
                            }

                            // Physics Simulation
                            // Random factor to simulate natural fluctuation
                            Random rnd = new Random();
                            double noise = (rnd.NextDouble() * 0.2) - 0.1; // +/- 0.1
                            double step = 0.5 + noise;
                            bool changed = false;

                            bool isCooling = mode == "cooling" || (mode == "auto" && outsideTemp > 22);
                            bool isHeating = mode == "heating" || (mode == "auto" && outsideTemp <= 22);
                            string deviceName = docData.ContainsKey("name") ? docData["name"].ToString() : "Unknown AC";

                            // If AC is OFF or target reached in auto mode, drift toward outside temperature
                            if (!isActive || (mode == "auto" && Math.Abs(currentTemp - targetTemp) < 0.5))
                            {
                                // Drift slowly toward outside temperature
                                double driftStep = 0.1 + (noise * 0.5);
                                if (Math.Abs(currentTemp - outsideTemp) > 0.1)
                                {
                                    if (currentTemp > outsideTemp)
                                    {
                                        currentTemp -= driftStep;
                                        if (currentTemp < outsideTemp) currentTemp = outsideTemp;
                                    }
                                    else
                                    {
                                        currentTemp += driftStep;
                                        if (currentTemp > outsideTemp) currentTemp = outsideTemp;
                                    }
                                    changed = true;
                                    _logger.LogInformation($"[AC Drift] {deviceName}: {currentTemp:F1}°C → Outside {outsideTemp:F1}°C (Active: {isActive})");
                                }
                            }
                            // AC is ON and actively heating/cooling
                            else if (isActive)
                            {
                                // Mode-specific temperature behavior
                                if (isCooling && currentTemp > targetTemp)
                                {
                                    // Cooling mode: only decrease temperature toward target
                                    currentTemp -= step;
                                    if (currentTemp < targetTemp) currentTemp = targetTemp;
                                    changed = true;
                                    _logger.LogInformation($"[AC Cooling] {deviceName}: {currentTemp:F1}°C → {targetTemp:F1}°C");
                                }
                                else if (isHeating && currentTemp < targetTemp)
                                {
                                    // Heating mode: only increase temperature toward target
                                    currentTemp += step;
                                    if (currentTemp > targetTemp) currentTemp = targetTemp;
                                    changed = true;
                                    _logger.LogInformation($"[AC Heating] {deviceName}: {currentTemp:F1}°C → {targetTemp:F1}°C");
                                }
                                else if (mode == "fan")
                                {
                                    // Fan mode: drift toward outside temperature
                                    double driftStep = 0.1 + (noise * 0.5);
                                    if (Math.Abs(currentTemp - outsideTemp) > 0.1)
                                    {
                                        if (currentTemp > outsideTemp)
                                        {
                                            currentTemp -= driftStep;
                                            if (currentTemp < outsideTemp) currentTemp = outsideTemp;
                                        }
                                        else
                                        {
                                            currentTemp += driftStep;
                                            if (currentTemp > outsideTemp) currentTemp = outsideTemp;
                                        }
                                        changed = true;
                                        _logger.LogInformation($"[AC Fan] {deviceName}: {currentTemp:F1}°C → Outside {outsideTemp:F1}°C");
                                    }
                                }
                            }

                            // Notification Logic (Only when Active and moving to User Target)
                            bool targetReached = settings.ContainsKey("targetReached") && (bool)settings["targetReached"];

                            if (isActive && Math.Abs(currentTemp - targetTemp) < 0.2)
                            {
                                // Target reached
                                if (!targetReached)
                                {
                                    // Send notification
                                    object pathObj;
                                    if (docData.TryGetValue("path", out pathObj))
                                    {
                                        string path = pathObj.ToString();
                                        // Path format: users/{userId}/devices/{deviceId}
                                        // Extract userId
                                        string[] segments = path.Split('/');
                                        if (segments.Length >= 2 && segments[0] == "users")
                                        {
                                            string userId = segments[1];
                                            string notifDeviceName = docData.ContainsKey("name") ? docData["name"].ToString() : "Unknown AC";
                                            await _firestoreService.AddNotification(userId, "AC Target Reached", $"Your AC '{notifDeviceName}' has reached the target temperature of {targetTemp:F1}°C.");
                                            _logger.LogInformation($"[Notification] Sent for {notifDeviceName}");
                                        }
                                    }
                                    
                                    // Update flag
                                    settings["targetReached"] = true;
                                    changed = true;
                                }
                            }
                            else if (isActive && Math.Abs(currentTemp - targetTemp) > 1.0)
                            {
                                // Reset flag if we drift away significantly
                                if (targetReached)
                                {
                                    settings["targetReached"] = false;
                                    changed = true;
                                }
                            }
                            // Reset flag if turned off? Maybe not needed.

                            // Always update outside temperature in settings
                            settings["outsideTemp"] = _currentOutsideTemp;
                            changed = true; // Force update to sync outside temp

                            if (changed)
                            {
                                settings["currentTemp"] = currentTemp;
                                // Use the path we fetched in FirestoreService
                                object pathObj;
                                if (docData.TryGetValue("path", out pathObj))
                                {
                                     string devicePath = pathObj.ToString();
                                     // Validate path has even number of segments (collection/doc/collection/doc/...)
                                     int segmentCount = devicePath.Split('/').Length;
                                     if (segmentCount % 2 == 0)
                                     {
                                         await _firestoreService.UpdateDeviceSettings(devicePath, settings);
                                     }
                                     else
                                     {
                                         _logger.LogWarning($"[Simulation] Invalid path format: {devicePath} (segments: {segmentCount})");
                                     }
                                }
                            }
                        }
                    } // end foreach loop
               }
               catch (Exception ex)
               {
                   _logger.LogError(ex, "Error in Simulation Loop");
               }

                await Task.Delay(2000, stoppingToken); // Run every 2 seconds
            }
        }
    }
}
