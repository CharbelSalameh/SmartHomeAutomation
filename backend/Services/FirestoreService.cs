using Google.Cloud.Firestore;
using Microsoft.Extensions.Logging;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace backend.Services
{
    public class FirestoreService
    {
        private FirestoreDb _firestoreDb;
        private readonly string _projectId = "smarthomeautomation-34ee2"; // User's project ID from firebase.json
        private readonly ILogger<FirestoreService> _logger;

        public FirestoreService(ILogger<FirestoreService> logger)
        {
            _logger = logger;
            InitializeFirestore();
        }

        private void InitializeFirestore()
        {
            try
            {
                // This assumes GOOGLE_APPLICATION_CREDENTIALS is set OR serviceAccountKey.json is in the root
                // For a local run without EV set, we explicitly load it if it exists
                string path = "serviceAccountKey.json";
                if (System.IO.File.Exists(path))
                {
                    System.Environment.SetEnvironmentVariable("GOOGLE_APPLICATION_CREDENTIALS", path);
                    _logger.LogInformation("Using service account key: {path}", path);
                }
                
                _firestoreDb = FirestoreDb.Create(_projectId);
                _logger.LogInformation("Firestore initialized for project: {id}", _projectId);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to initialize Firestore. Real-time updates wont work.");
            }
        }

        public async Task ListenForDeviceUpdates(Func<string, Dictionary<string, object>, Task> onDeviceUpdated)
        {
            if (_firestoreDb == null) return;

            Query devicesQuery = _firestoreDb.CollectionGroup("devices");
            FirestoreChangeListener listener = devicesQuery.Listen(snapshot =>
            {
                foreach (DocumentChange change in snapshot.Changes)
                {
                    if (change.ChangeType == DocumentChange.Type.Modified || change.ChangeType == DocumentChange.Type.Added)
                    {
                        var deviceData = change.Document.ToDictionary();
                        // Add path so we know where to update back
                        deviceData["path"] = change.Document.Reference.Path;
                        
                         _ = onDeviceUpdated(change.Document.Id, deviceData);
                    }
                }
            });
            
            // Keep listener alive (this runs in background)
            // In a real app we might want to return the listener to stop it later.
            await Task.CompletedTask;
        }

        public async Task<List<Dictionary<string, object>>> GetAllDevices()
        {
            if (_firestoreDb == null) return new List<Dictionary<string, object>>();
            // Query all 'devices' collections across all users
            var snapshot = await _firestoreDb.CollectionGroup("devices").GetSnapshotAsync();
            var list = new List<Dictionary<string, object>>();
            foreach (var doc in snapshot.Documents)
            {
                var data = doc.ToDictionary();
                data["id"] = doc.Id;
                // Extract relative path by removing the "projects/.../databases/.../documents/" prefix
                string fullPath = doc.Reference.Path;
                string relativePath = fullPath;
                int documentsIndex = fullPath.IndexOf("/documents/");
                if (documentsIndex >= 0)
                {
                    relativePath = fullPath.Substring(documentsIndex + "/documents/".Length);
                }
                data["path"] = relativePath;
                list.Add(data);
            }
            return list;
        }

        public async Task UpdateDeviceSettings(string devicePath, Dictionary<string, object> settings)
        {
             if (_firestoreDb == null) return;
             // Use the exact path provided
             DocumentReference docRef = _firestoreDb.Document(devicePath);
             await docRef.UpdateAsync("settings", settings);
        }

        public async Task AddNotification(string userId, string title, string message)
        {
            if (_firestoreDb == null) return;
            
            // Notifications stored in users/{userId}/notifications
            // We need to parse userId from the device path if we don't have it explicitly, 
            // OR we can rely on the caller passing it.
            // Since our devices are at users/{userId}/devices/{deviceId}, we can extract it if needed.
            // But let's assume valid userId is passed.

            if (string.IsNullOrEmpty(userId)) return;

            var notification = new Dictionary<string, object>
            {
                { "title", title },
                { "message", message },
                { "timestamp", Timestamp.GetCurrentTimestamp() },
                { "isRead", false }
            };

            await _firestoreDb.Collection("users").Document(userId).Collection("notifications").AddAsync(notification);
        }
    }
}
