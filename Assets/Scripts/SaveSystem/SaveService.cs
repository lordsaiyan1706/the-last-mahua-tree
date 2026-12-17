using System;
using System.IO;
using UnityEngine;

namespace MahuaTree.SaveSystem
{
    /// <summary>
    /// JSON save files in Application.persistentDataPath. Writes go to a temp file first and
    /// are then swapped in, so a crash mid-write never corrupts the previous save.
    /// </summary>
    public sealed class SaveService
    {
        readonly string directory;

        public SaveService(string directory)
        {
            this.directory = directory;
        }

        public static SaveService CreateDefault() => new SaveService(Application.persistentDataPath);

        string ProgressPath => Path.Combine(directory, "progress.json");
        string SettingsPath => Path.Combine(directory, "settings.json");

        public bool HasProgress => File.Exists(ProgressPath);

        public SaveData LoadProgress() => Load<SaveData>(ProgressPath);
        public void SaveProgress(SaveData data)
        {
            data.version = SaveData.CurrentVersion;
            data.lastSavedUtc = DateTime.UtcNow.ToString("o");
            Write(ProgressPath, data);
        }

        public void DeleteProgress()
        {
            if (File.Exists(ProgressPath)) File.Delete(ProgressPath);
        }

        public SettingsData LoadSettings() => Load<SettingsData>(SettingsPath) ?? new SettingsData();
        public void SaveSettings(SettingsData data) => Write(SettingsPath, data);

        T Load<T>(string path) where T : class
        {
            try
            {
                if (!File.Exists(path)) return null;
                var json = File.ReadAllText(path);
                return string.IsNullOrWhiteSpace(json) ? null : JsonUtility.FromJson<T>(json);
            }
            catch (Exception e)
            {
                Debug.LogWarning($"Could not read save file '{path}': {e.Message}");
                return null;
            }
        }

        void Write<T>(string path, T data)
        {
            try
            {
                Directory.CreateDirectory(directory);
                string temp = path + ".tmp";
                File.WriteAllText(temp, JsonUtility.ToJson(data, true));
                if (File.Exists(path)) File.Replace(temp, path, null);
                else File.Move(temp, path);
            }
            catch (Exception e)
            {
                Debug.LogError($"Could not write save file '{path}': {e.Message}");
            }
        }
    }
}
