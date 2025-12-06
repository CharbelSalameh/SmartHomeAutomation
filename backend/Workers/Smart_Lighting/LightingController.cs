using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Smart_Home_Automation.Smart_Lighting
{
    public class LightingController
    {
        private List<Light> lights;
        private CancellationTokenSource cts;

        public IReadOnlyList<Light> Lights => lights.AsReadOnly();

        public event EventHandler<string> StatusChanged;
        protected void OnStatusChanged(string message)
        {
            StatusChanged?.Invoke(this, message);
        }
        public LightingController()
        {
            lights = new List<Light>();
            cts = new CancellationTokenSource();

            Console.WriteLine("LightingController initialized.");
        }


        public void AddLight(Light light)
        {
            lights.Add(light);
            OnStatusChanged($"Light {light.Id} ({light.Location}) added to controller.");
        }


        public async Task TurnOnAllAsync()
        {
            OnStatusChanged("Turning on all lights...");


            List<Task> tasks = new List<Task>();

            foreach (var light in lights)
            {

                tasks.Add(TurnOnLightAsync(light));
            }

            await Task.WhenAll(tasks);

            OnStatusChanged("All lights are now ON.");
        }

        public async Task TurnOffAllAsync()
        {
            OnStatusChanged("Turning off all lights...");

            List<Task> tasks = new List<Task>();

            foreach (var light in lights)
            {
                tasks.Add(TurnOffLightAsync(light));
            }

            await Task.WhenAll(tasks);

            OnStatusChanged("All lights are now OFF.");
        }

        private async Task TurnOnLightAsync(Light light)
        {

            await Task.Delay(500);
            light.TurnOn();
        }

        private async Task TurnOffLightAsync(Light light)
        {

            await Task.Delay(500);
            light.TurnOff();
        }

       
        public async Task ScheduleLightAsync(int lightId, TimeSpan delay, bool turnOn = true, CancellationToken? token = null)
        {

            Light? light = lights.FirstOrDefault(l => l.Id == lightId);

            if (light == null)
            {
                OnStatusChanged($"Light {lightId} not found.");
                return;
            }

            CancellationToken cancellationToken = token ?? cts.Token;

            try
            {
                string action = turnOn ? "turn ON" : "turn OFF";
                OnStatusChanged($"Light {lightId} ({light.Location}) scheduled to {action} in {delay.TotalSeconds} seconds.");

                await Task.Delay(delay, cancellationToken);

                if (turnOn)
                {
                    light.TurnOn();
                }
                else
                {
                    light.TurnOff();
                }

                OnStatusChanged($"Scheduled action completed for Light {lightId}.");
            }
            catch (TaskCanceledException)
            {

                OnStatusChanged($"Scheduled action for Light {lightId} ({light.Location}) was CANCELLED.");
            }
            catch (Exception ex)
            {
                OnStatusChanged($"Error scheduling Light {lightId}: {ex.Message}");
            }
        }

        public async Task ScheduleMultipleLightsAsync(Dictionary<int, TimeSpan> schedule, bool turnOn = true)
        {
            OnStatusChanged($"Scheduling {schedule.Count} lights...");

            List<Task> tasks = new List<Task>();

            foreach (var kvp in schedule)
            {
                int lightId = kvp.Key;
                TimeSpan delay = kvp.Value;

                tasks.Add(ScheduleLightAsync(lightId, delay, turnOn, cts.Token));
            }

            await Task.WhenAll(tasks);

            OnStatusChanged("All scheduled operations completed.");
        }

        public void CancelAllSchedules()
        {
            OnStatusChanged("Cancelling all scheduled light operations...");

            cts.Cancel();

            cts = new CancellationTokenSource();

            OnStatusChanged("All scheduled operations cancelled. Ready for new schedules.");
        }

        public async Task TurnOnLightsForSecurityAsync(string zone)
        {
            OnStatusChanged($"SECURITY ALERT in {zone} - Turning on nearby lights!");

            var zoneLights = lights.Where(l => l.Location.Contains(zone, StringComparison.OrdinalIgnoreCase)).ToList();

            if (zoneLights.Any())
            {
                List<Task> tasks = new List<Task>();

                foreach (var light in zoneLights)
                {
                    tasks.Add(TurnOnLightAsync(light));
                }

                await Task.WhenAll(tasks);
                OnStatusChanged($"{zoneLights.Count} light(s) turned on for security in {zone}.");
            }
            else
            {
                OnStatusChanged($"No lights found in zone: {zone}");
            }
        }
        public void DisplayStatus()
        {
            OnStatusChanged($"Total Lights: {lights.Count}");
            OnStatusChanged($"Lights ON: {lights.Count(l => l.IsOn)}");
            OnStatusChanged($"Lights OFF: {lights.Count(l => !l.IsOn)}");

            foreach (var light in lights)
            {
                OnStatusChanged($"  {light}");
            }
        }
        public async Task EmergencyModeAsync()
        {
            OnStatusChanged("EMERGENCY MODE ACTIVATED - All lights ON!");

            CancelAllSchedules();

            List<Task> tasks = lights.Select(light => Task.Run(() => light.TurnOn())).ToList();
            await Task.WhenAll(tasks);

            OnStatusChanged("Emergency mode: All lights activated.");
        }

        public async Task SunsetRoutineAsync(CancellationToken? token = null)
        {
            CancellationToken cancellationToken = token ?? cts.Token;

            OnStatusChanged("Starting sunset routine...");

            try
            {
                int delayIncrement = 0;

                foreach (var light in lights)
                {
                    OnStatusChanged($"Scheduling {light.Location} to turn on in {delayIncrement} seconds...");

                    _ = Task.Run(async () =>
                    {
                        await Task.Delay(TimeSpan.FromSeconds(delayIncrement), cancellationToken);
                        light.TurnOn();
                    }, cancellationToken);

                    delayIncrement += 3;
                }

                await Task.Delay(TimeSpan.FromSeconds(delayIncrement), cancellationToken);

                OnStatusChanged("Sunset routine completed.");
            }
            catch (TaskCanceledException)
            {
                OnStatusChanged("Sunset routine was CANCELLED.");
            }
        }
    }
}