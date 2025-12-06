using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Smart_Home_Automation.Climate_Controle
{
    public class AirConditioner
    {
        private bool isOn;
        private ACMode mode;
        public bool IsOn => isOn;
        public ACMode Mode => mode;

        public AirConditioner()
        {
            isOn = false;
            mode = ACMode.Off;
        }

        public event EventHandler<string> StatusChanged;
        private void OnStatusChanged(string message)
        {
            StatusChanged?.Invoke(this, message);
        }
        public void turnOn()
        {
            if (!isOn)
            {
                isOn = true;
                OnStatusChanged("Air Conditioner powered ON");
            }
        }

        public void turnOff()
        {
            if (isOn)
            {
                isOn = false;
                mode = ACMode.Off;
                OnStatusChanged("Air Conditioner powered OFF");
            }
        }

        public void heatUp()
        {
            if (isOn)
            {
                if (mode != ACMode.Heating)
                {
                    mode = ACMode.Heating;
                    OnStatusChanged("AC Mode: HEATING");
                }
            }
            else
            {
                OnStatusChanged("Cannot heat - AC is OFF. Turn on first.");
            }
        }

        public void coolDown()
        {
            if (isOn)
            {
                if (mode != ACMode.Cooling)
                {
                    mode = ACMode.Cooling;
                    OnStatusChanged("AC Mode: COOLING");
                }
            }
            else
            {
                OnStatusChanged("Cannot cool - AC is OFF. Turn on first.");
            }
        }

        public void setModeOff()
        {
            if (isOn && mode != ACMode.Off)
            {
                mode = ACMode.Off;
                OnStatusChanged("AC Compressor PAUSED (AC still on, ready to resume)");
            }
        }

        public string GetStatus()
        {
            if (!isOn)
            {
                return "OFF (Powered Down)";
            }
            else
            {
                return mode switch
                {
                    ACMode.Off => "ON (Compressor Idle)",
                    ACMode.Heating => "ON (Heating)",
                    ACMode.Cooling => "ON (Cooling)",
                    _ => "Unknown"
                };
            }
        }
        public override string ToString()
        {
            return $"AC Status: {GetStatus()}";
        }
    }
}

public enum ACMode
{
    Off,
    Cooling,
    Heating
}