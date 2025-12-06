using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Smart_Home_Automation.Climate_Controle
{
    public class ThermostateManager
    {
        private double currentTemp;
        private double targetTemp;
        private readonly object tempLock;
        private AirConditioner airConditioner;
        private List<ThermoSensor> sensors;
        public double currentTemperature => currentTemp;

        public event EventHandler<string> StatusChanged;
        protected void OnStatusChanged(string message)
        {
            StatusChanged?.Invoke(this, message);
        }
        public double targetTemperature
        {
            get => targetTemp;
            set
            {
                Monitor.Enter(tempLock);
                try
                {
                    targetTemp = value;
                    OnStatusChanged($"Target temperature updated to {targetTemp}°C");
                }
                finally
                {
                    Monitor.Exit(tempLock);
                }
            }
        }
        public ThermostateManager(double targetTemp)
        {
            this.targetTemp = targetTemp;
            currentTemp = 20.0;
            tempLock = new object();
            airConditioner = new AirConditioner();
            sensors = new List<ThermoSensor>();

            OnStatusChanged($"ThermostateManager initialized with target: {targetTemp}°C");
        }

        public void AddSensor(ThermoSensor sensor)
        {
            sensors.Add(sensor);
            OnStatusChanged($"ThermoSensor {sensor.Id} added to manager.");
        }

        public void updateSensorReading(int sensorId, string zoneName, double temperature)
        {
            Monitor.Enter(tempLock);
            try
            {
                OnStatusChanged($"[Sensor {sensorId} - {zoneName}] Reading: {temperature}°C");

                currentTemp = temperature;

                adjustTemp();
            }
            finally
            {
                Monitor.Exit(tempLock);
            }
        }

        public void getCurrentDisplay()
        {
            Monitor.Enter(tempLock);
            try
            {
                OnStatusChanged($"Current Temperature: {currentTemp}°C");
                OnStatusChanged($"Target Temperature:  {targetTemp}°C");
                OnStatusChanged($"AC Status: {(airConditioner.IsOn ? "ON" : "OFF")}");
                if (airConditioner.IsOn)
                {
                    OnStatusChanged($"AC Mode: {airConditioner.Mode}");
                }
            }
            finally
            {
                Monitor.Exit(tempLock);
            }
        }

        public void adjustTemp()
        {
            double difference = currentTemp - targetTemp;
            double tolerance = 0.5;
            double modeSwitchTolerance = 2.0;  

            if (difference > modeSwitchTolerance)
            {

                if (!airConditioner.IsOn)
                {
                    airConditioner.turnOn();
                    airConditioner.coolDown();
                    OnStatusChanged($"AC turned ON - Cooling (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
                else if (airConditioner.Mode == ACMode.Heating)
                {
                    // Switch from heating to cooling
                    airConditioner.coolDown();
                    OnStatusChanged($"AC switched to Cooling (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
                else if (airConditioner.Mode == ACMode.Off)
                {
                    // AC is on but compressor is off, turn cooling back on
                    airConditioner.coolDown();
                    OnStatusChanged($"AC Cooling resumed (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
            }
            else if (difference < -modeSwitchTolerance)
            {

                if (!airConditioner.IsOn)
                {
                    airConditioner.turnOn();
                    airConditioner.heatUp();
                    OnStatusChanged($"AC turned ON - Heating (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
                else if (airConditioner.Mode == ACMode.Cooling)
                {

                    airConditioner.heatUp();
                    OnStatusChanged($"AC switched to Heating (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
                else if (airConditioner.Mode == ACMode.Off)
                {

                    airConditioner.heatUp();
                    OnStatusChanged($"AC Heating resumed (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
            }
            else if (difference > tolerance)
            {

                if (airConditioner.IsOn && airConditioner.Mode == ACMode.Cooling)
                {

                    OnStatusChanged($"AC Cooling continues (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
                else if (airConditioner.IsOn && airConditioner.Mode == ACMode.Heating)
                {

                    airConditioner.setModeOff();
                    OnStatusChanged($"AC Compressor paused - Temperature approaching target (Current: {currentTemp}°C)");
                }
                else if (!airConditioner.IsOn)
                {

                    airConditioner.turnOn();
                    airConditioner.coolDown();
                    OnStatusChanged($"AC turned ON - Cooling (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
            }
            else if (difference < -tolerance)
            {

                if (airConditioner.IsOn && airConditioner.Mode == ACMode.Heating)
                {

                    OnStatusChanged($"AC Heating continues (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
                else if (airConditioner.IsOn && airConditioner.Mode == ACMode.Cooling)
                {

                    airConditioner.setModeOff();
                    OnStatusChanged($"AC Compressor paused - Temperature approaching target (Current: {currentTemp}°C)");
                }
                else if (!airConditioner.IsOn)
                {

                    airConditioner.turnOn();
                    airConditioner.heatUp();
                    OnStatusChanged($"AC turned ON - Heating (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
            }
            else
            {

                if (airConditioner.IsOn && airConditioner.Mode != ACMode.Off)
                {
                    airConditioner.setModeOff();
                    OnStatusChanged($"AC Compressor paused - Temperature optimal (Current: {currentTemp}°C, Target: {targetTemp}°C)");
                }
            }
        }

        public void StartAllSensors()
        {
            foreach (var sensor in sensors)
            {
                sensor.StartSensor();
            }
            OnStatusChanged($"All {sensors.Count} sensors started.");
        }

        public void StopAllSensors()
        {
            foreach (var sensor in sensors)
            {
                sensor.StopSensor();
            }
            OnStatusChanged($"All {sensors.Count} sensors stopped.");
        }
        public string GetStatus()
        {
            if (!airConditioner.IsOn)
            {
                return "OFF (Powered Down)";
            }
            else
            {
                return airConditioner.Mode switch
                {
                    ACMode.Off => "ON (Compressor Idle)",
                    ACMode.Heating => "ON (Heating)",
                    ACMode.Cooling => "ON (Cooling)",
                    _ => "Unknown"
                };
            }
        }
    }
}