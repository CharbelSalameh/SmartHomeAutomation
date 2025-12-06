using Smart_Home_Automation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Smart_Home_Automation.Security_System
{
    public class SecuritySensor : Sensor
    {
        private SecurityMonitor monitor;

        public SecuritySensor(int id, string zoneName, SecurityMonitor monitor)
            : base(id, zoneName)
        {
            this.monitor = monitor;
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

            while (IsRunning)
            {
                bool motionDetected = random.Next(0, 100) < 10;

                if (motionDetected)
                {
                    OnStatusChanged($"[SecuritySensor {Id}] MOTION DETECTED in {ZoneName}!");

                    monitor.OnMotionDetected(ZoneName, Id);
                }
                else
                {
                    OnStatusChanged($"[SecuritySensor {Id}] {ZoneName} - All clear");
                }

                Thread.Sleep(3000);
            }
            OnStatusChanged($"SecuritySensor {Id} in {ZoneName} has stopped running.");
        }
    }
}
