using Smart_Home_Automation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Text;
using System.Threading.Tasks;


namespace Smart_Home_Automation.Climate_Controle
{
    public class ThermoSensor : Sensor
    {
        private ThermostateManager manager;

        public ThermoSensor(int id, string zoneName, ThermostateManager manager, bool isRunning = false)
            : base(id, zoneName, isRunning)
        {
            this.manager = manager;
        }

        public override void StartSensor()
        {
            base.StartSensor();
        }

        public override void StopSensor()
        {
            base.StopSensor();
        }

        protected override void runSensor()
        {
            const double AMBIENT_TEMP_MIN = 19.0;
            const double AMBIENT_TEMP_MAX = 22.0;
            const double AMBIENT_TEMP_CENTER = 20.5;

            while (IsRunning)
            {
                double currentTemp = manager.currentTemperature;
                double targetTemp = manager.targetTemperature;
                double newTemperature;

                string acStatus = manager.GetStatus();
                bool isACRunning = acStatus.Contains("Heating") || acStatus.Contains("Cooling");

                if (isACRunning)
                {

                    double difference = currentTemp - targetTemp;

                    if (Math.Abs(difference) < 0.5)
                    {
                        // Maintain target temperature
                        newTemperature = currentTemp + (random.NextDouble() * 0.6 - 0.3);
                        OnStatusChanged($"Sensor {Id}: Maintaining temperature at {currentTemp:F1}°C");
                    }
                    else if (difference > 0)
                    {
                        // Cooling down
                        double decrease = 0.3 + random.NextDouble() * 1.2;
                        newTemperature = currentTemp - decrease;

                        if (newTemperature < targetTemp - 0.5)
                            newTemperature = targetTemp - random.NextDouble() * 0.5;

                        OnStatusChanged($"Sensor {Id}: Cooling from {currentTemp:F1}°C to {newTemperature:F1}°C");
                    }
                    else
                    {
                        // Heating up
                        double increase = 0.3 + random.NextDouble() * 1.2;
                        newTemperature = currentTemp + increase;

                        if (newTemperature > targetTemp + 0.5)
                            newTemperature = targetTemp + random.NextDouble() * 0.5;

                        OnStatusChanged($"Sensor {Id}: Heating from {currentTemp:F1}°C to {newTemperature:F1}°C");
                    }
                }
                else
                {
                    if (currentTemp < AMBIENT_TEMP_MIN)
                    {

                        double increase = 0.2 + random.NextDouble() * 0.6;
                        newTemperature = currentTemp + increase;

                        if (newTemperature > AMBIENT_TEMP_CENTER)
                            newTemperature = AMBIENT_TEMP_MIN + random.NextDouble() * 1.5;

                        OnStatusChanged($"Sensor {Id}: Natural warming - {currentTemp:F1}°C → {newTemperature:F1}°C (AC OFF)");
                    }
                    else if (currentTemp > AMBIENT_TEMP_MAX)
                    {
                        double decrease = 0.2 + random.NextDouble() * 0.6;
                        newTemperature = currentTemp - decrease;

                        if (newTemperature < AMBIENT_TEMP_CENTER)
                            newTemperature = AMBIENT_TEMP_MAX - random.NextDouble() * 1.5;

                        OnStatusChanged($"Sensor {Id}: Natural cooling - {currentTemp:F1}°C → {newTemperature:F1}°C (AC OFF)");
                    }
                    else
                    {

                        double driftToCenter = (AMBIENT_TEMP_CENTER - currentTemp) * 0.1;
                        double randomFluctuation = (random.NextDouble() * 0.4 - 0.2);
                        newTemperature = currentTemp + driftToCenter + randomFluctuation;


                        newTemperature = Math.Max(AMBIENT_TEMP_MIN, Math.Min(AMBIENT_TEMP_MAX, newTemperature));

                        OnStatusChanged($"Sensor {Id}: Stable at {currentTemp:F1}°C (AC OFF, ambient range)");
                    }
                }

                newTemperature = Math.Round(newTemperature, 2);
                manager.updateSensorReading(Id, ZoneName, newTemperature);
                Thread.Sleep(2000);
            }

            OnStatusChanged($"ThermoSensor {Id} in {ZoneName} has stopped running.");
        }
    }
}