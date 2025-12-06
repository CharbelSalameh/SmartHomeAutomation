using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Smart_Home_Automation.Security_System
{
    public class SecurityMonitor
    {
        private bool alarmOn;
        private ManualResetEvent motionEvent;
        private List<SecuritySensor> sensors;
        private Thread monitorThread;
        private bool isRunning;

        public bool AlarmOn => alarmOn;

        public event EventHandler<string> StatusChanged;

        public event EventHandler<AlarmEventArgs> AlarmTriggered;

        public SecurityMonitor()
        {
            alarmOn = false;
            motionEvent = new ManualResetEvent(false);
            sensors = new List<SecuritySensor>();
            isRunning = false;

            OnStatusChanged("SecurityMonitor initialized.");
        }

        private void OnStatusChanged(string message)
        {
            StatusChanged?.Invoke(this, message);
        }

        public void AddSensor(SecuritySensor sensor)
        {
            sensors.Add(sensor);
            sensor.StatusChanged += (s, msg) => OnStatusChanged(msg);
            OnStatusChanged($"SecuritySensor {sensor.Id} added to monitor.");
        }

        public void StartMonitoring()
        {
            if (!isRunning)
            {
                isRunning = true;

                foreach (var sensor in sensors)
                {
                    sensor.StartSensor();
                }

                monitorThread = new Thread(MonitorLoop);
                monitorThread.IsBackground = true;
                monitorThread.Start();

                OnStatusChanged($"Security monitoring started with {sensors.Count} sensors.");
            }
        }

        public void StopMonitoring()
        {
            if (isRunning)
            {
                isRunning = false;

                foreach (var sensor in sensors)
                {
                    sensor.StopSensor();
                }

                motionEvent.Set();

                if (monitorThread != null && monitorThread.IsAlive)
                {
                    monitorThread.Join(2000);
                }

                OnStatusChanged("Security monitoring stopped.");
            }
        }

        public void OnMotionDetected(string zone, int sensorId)
        {
            OnStatusChanged($"[SecurityMonitor] Motion signal received from Sensor {sensorId} in {zone}");

            motionEvent.Set();

            TriggerAlarm(zone, sensorId);
        }

        public void TriggerAlarm(string zone, int sensorId)
        {
            if (!alarmOn)
            {

                alarmOn = true;

                string alarmMessage = $"\tALARM TRIGGERED!\n" +
                                     $"Zone: {zone,-25}\n" +
                                     $"Sensor ID: {sensorId,-19}\n" +
                                     $"Time: {DateTime.Now:HH:mm:ss}";

                OnStatusChanged(alarmMessage);

                AlarmTriggered?.Invoke(this, new AlarmEventArgs(zone, sensorId, DateTime.Now));
            }
            else
            {

                string additionalAlarmMessage = $"\tADDITIONAL MOTION DETECTED!\n" +
                                               $"Zone: {zone,-25}\n" +
                                               $"Sensor ID: {sensorId,-19}\n" +
                                               $"Time: {DateTime.Now:HH:mm:ss}\n" +
                                               $"(Alarm already active)";

                OnStatusChanged(additionalAlarmMessage);
  
                AlarmTriggered?.Invoke(this, new AlarmEventArgs(zone, sensorId, DateTime.Now));
            }
        }

        public void ResetAlarm()
        {
            if (alarmOn)
            {
                alarmOn = false;
                motionEvent.Reset();

                OnStatusChanged("Alarm has been RESET. System ready.");
            }
        }

        private void MonitorLoop()
        {
            OnStatusChanged("Monitor thread started - Waiting for motion signals...");

            while (isRunning)
            {
                OnStatusChanged("[Monitor] Waiting for motion event...");

                bool signaled = motionEvent.WaitOne(5000);

                if (signaled && isRunning)
                {
                    OnStatusChanged("[Monitor] Motion event received! Processing...");

                    Thread.Sleep(2000);

                    if (alarmOn)
                    {
                        OnStatusChanged("[Monitor] Alarm is active. Call ResetAlarm() to reset when safe.");
                    }

                    motionEvent.Reset();
                }
                else if (!signaled)
                {
                    OnStatusChanged("[Monitor] No motion detected in last 5 seconds - All clear.");
                }
            }

            OnStatusChanged("Monitor thread stopped.");
        }

        public string GetStatusDisplay()
        {
            string display = $"Security Status: {(alarmOn ? "ALARM ACTIVE" : "All Clear")}\n";
            display += $"Active Sensors: {sensors.Count}\n";
            display += $"Monitoring: {(isRunning ? "Active" : "Inactive")}\n";
            return display;
        }
    }


    public class AlarmEventArgs : EventArgs
    {
        public string Zone { get; }
        public int SensorId { get; }
        public DateTime Timestamp { get; }

        public AlarmEventArgs(string zone, int sensorId, DateTime timestamp)
        {
            Zone = zone;
            SensorId = sensorId;
            Timestamp = timestamp;
        }
    }
}