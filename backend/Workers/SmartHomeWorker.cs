using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Smart_Home_Automation.Climate_Controle;
using Smart_Home_Automation.Security_System;
using Smart_Home_Automation.Smart_Lighting;
using System;
using System.Threading;
using System.Threading.Tasks;

namespace backend.Workers
{
    public class SmartHomeWorker : BackgroundService
    {
        private readonly ILogger<SmartHomeWorker> _logger;
        
        // Managers
        private ThermostateManager _thermostatManager;
        private SecurityMonitor _securityMonitor;
        private LightingController _lightingController;

        public SmartHomeWorker(ILogger<SmartHomeWorker> logger)
        {
            _logger = logger;
        }

        public override Task StartAsync(CancellationToken cancellationToken)
        {
            _logger.LogInformation("=== Smart Home System Initializing ===");

            // 1. Setup Climate Control
            _thermostatManager = new ThermostateManager(22.0);
            _thermostatManager.StatusChanged += (s, msg) => _logger.LogInformation("[Climate]: {msg}", msg);
            
            _thermostatManager.AddSensor(new ThermoSensor(1, "Living Room", _thermostatManager));
            _thermostatManager.AddSensor(new ThermoSensor(2, "Master Bedroom", _thermostatManager));

            // 2. Setup Security System
            _securityMonitor = new SecurityMonitor();
            _securityMonitor.StatusChanged += (s, msg) => _logger.LogInformation("[Security]: {msg}", msg);
            
            _securityMonitor.AddSensor(new SecuritySensor(101, "Front Door", _securityMonitor));
            _securityMonitor.AddSensor(new SecuritySensor(102, "Back Window", _securityMonitor));

            // 3. Setup Lighting
            _lightingController = new LightingController();
            _lightingController.StatusChanged += (s, msg) => _logger.LogInformation("[Lighting]: {msg}", msg);

            _lightingController.AddLight(new Light(201, "Living Room Main"));
            _lightingController.AddLight(new Light(202, "Kitchen Spot"));

            // Start Systems
            _logger.LogInformation("Starting all subsystems...");
            _thermostatManager.StartAllSensors();
            _securityMonitor.StartMonitoring();
            // Lighting doesn't have a "loop" but we can turn lights on to test
            _ = _lightingController.TurnOnAllAsync();

            return base.StartAsync(cancellationToken);
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            while (!stoppingToken.IsCancellationRequested)
            {
                // Periodic status updates
                _thermostatManager.getCurrentDisplay();
                _logger.LogInformation(_securityMonitor.GetStatusDisplay());
                _lightingController.DisplayStatus();

                await Task.Delay(15000, stoppingToken); // Log every 15 seconds
            }
        }

        public override Task StopAsync(CancellationToken cancellationToken)
        {
            _logger.LogInformation("=== Smart Home System Stopping ===");
            _thermostatManager.StopAllSensors();
            _securityMonitor.StopMonitoring();
            _ = _lightingController.TurnOffAllAsync();
            return base.StopAsync(cancellationToken);
        }
    }
}
