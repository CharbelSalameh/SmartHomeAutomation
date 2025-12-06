using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Smart_Home_Automation.Smart_Lighting
{
    public class Light
    {
        private int id;
        private string location;
        private bool isOn;

        public int Id => id;
        public string Location => location;
        public bool IsOn => isOn;
        public event EventHandler<string> StatusChanged;
        protected void OnStatusChanged(string message)
        {
            StatusChanged?.Invoke(this, message);
        }
        public Light(int id, string location)
        {
            this.id = id;
            this.location = location;
            isOn = false;  // Lights start off

            OnStatusChanged($"Light {id} created in {location}");
        }

        // Turn the light on
        public void TurnOn()
        {
            if (!isOn)
            {
                isOn = true;
                OnStatusChanged($"Light {id} ({location}) turned ON");
            }
        }

        // Turn the light off
        public void TurnOff()
        {
            if (isOn)
            {
                isOn = false;
                OnStatusChanged($"Light {id} ({location}) turned OFF");
            }
        }

        public override string ToString()
        {
            return $"Light {id} - {location}: {(isOn ? "ON ✓" : "OFF ✗")}";
        }
    }
}