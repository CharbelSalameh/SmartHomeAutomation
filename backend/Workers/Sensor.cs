using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace Smart_Home_Automation
{
    public abstract class Sensor
    {
        private int id;
        private bool isRunning;
        private Thread sensorThread;
        private string zoneName;
        protected Random random;

        public event EventHandler<string> StatusChanged;
        protected void OnStatusChanged(string message)
        {
            StatusChanged?.Invoke(this, message);
        }
        public int Id => id;
        public string ZoneName => zoneName;
        public bool IsRunning => isRunning;

        public Sensor(int id, string zoneName, bool isRunning = false)
        {
            this.id = id;
            this.zoneName = zoneName;
            this.isRunning = isRunning;
            this.random = new Random();
        }
        public virtual void StartSensor()
        {
            if (!isRunning)
            {
                isRunning = true;
                sensorThread = new Thread(runSensor)
                {
                    IsBackground = true
                };
                sensorThread.Start();
                OnStatusChanged($"Sensor {id} in {zoneName} started.");
            }
        }

        public virtual void StopSensor()
        {
            if (isRunning)
            {
                isRunning = false;
                if (sensorThread != null && sensorThread.IsAlive)
                {
                    sensorThread.Join(1000);
                }
                OnStatusChanged($"Sensor {id} in {zoneName} stopped.");
            }
        }
        protected abstract void runSensor();
    }
}
