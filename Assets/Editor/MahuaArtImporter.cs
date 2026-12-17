using System;
using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace MahuaTree.EditorTools
{
    /// <summary>
    /// Applies sprite import settings to everything under Assets/Art using
    /// Assets/Art/art_manifest.json (written by Tools/ArtGen/generate_all.py):
    /// pixels-per-unit, pivot, 9-slice border, wrap mode and mesh type.
    /// Artist-made replacements keep working: just keep (or update) their manifest entry.
    /// </summary>
    public sealed class MahuaArtImporter : AssetPostprocessor
    {
        const string ManifestPath = "Assets/Art/art_manifest.json";

        [Serializable] public sealed class SpriteEntry
        {
            public string path;
            public float ppu = 128f;
            public float[] pivot = { 0.5f, 0.5f };
            public float[] border;
            public string wrap = "clamp";
            public bool fullRect;
        }

        [Serializable] public sealed class AnimationEntry
        {
            public string name;
            public float fps = 10f;
            public int frames;
            public bool loop = true;
        }

        [Serializable] public sealed class Manifest
        {
            public SpriteEntry[] sprites = Array.Empty<SpriteEntry>();
            public AnimationEntry[] animations = Array.Empty<AnimationEntry>();
        }

        static Manifest cached;
        static DateTime cachedStamp;
        static Dictionary<string, SpriteEntry> lookup;

        public static Manifest LoadManifest()
        {
            if (!File.Exists(ManifestPath)) return new Manifest();
            var stamp = File.GetLastWriteTimeUtc(ManifestPath);
            if (cached == null || stamp != cachedStamp)
            {
                cached = JsonUtility.FromJson<Manifest>(File.ReadAllText(ManifestPath)) ?? new Manifest();
                cachedStamp = stamp;
                lookup = new Dictionary<string, SpriteEntry>(StringComparer.OrdinalIgnoreCase);
                foreach (var s in cached.sprites) lookup[s.path] = s;
            }
            return cached;
        }

        static SpriteEntry Find(string assetPath)
        {
            LoadManifest();
            return lookup != null && lookup.TryGetValue(assetPath, out var e) ? e : null;
        }

        void OnPreprocessTexture()
        {
            if (!assetPath.StartsWith("Assets/Art/", StringComparison.OrdinalIgnoreCase)) return;
            var entry = Find(assetPath);
            var ti = (TextureImporter)assetImporter;

            ti.textureType = TextureImporterType.Sprite;
            ti.spriteImportMode = SpriteImportMode.Single;
            ti.mipmapEnabled = false;
            ti.alphaIsTransparency = true;
            ti.filterMode = FilterMode.Bilinear;
            ti.maxTextureSize = 2048;
            bool large = assetPath.Contains("/Backgrounds/") || assetPath.Contains("/Environments/");
            ti.textureCompression = large ? TextureImporterCompression.CompressedHQ : TextureImporterCompression.Uncompressed;

            if (entry == null) return; // unknown sprite: sensible defaults above, settings left to the artist

            var settings = new TextureImporterSettings();
            ti.ReadTextureSettings(settings);
            settings.spritePixelsPerUnit = entry.ppu;
            settings.spriteAlignment = (int)SpriteAlignment.Custom;
            settings.spritePivot = entry.pivot != null && entry.pivot.Length == 2 ? new Vector2(entry.pivot[0], entry.pivot[1]) : new Vector2(0.5f, 0.5f);
            settings.spriteMeshType = entry.fullRect ? SpriteMeshType.FullRect : SpriteMeshType.Tight;
            settings.spriteBorder = entry.border != null && entry.border.Length == 4
                ? new Vector4(entry.border[0], entry.border[1], entry.border[2], entry.border[3])
                : Vector4.zero;
            settings.wrapMode = entry.wrap == "repeat" ? TextureWrapMode.Repeat : TextureWrapMode.Clamp;
            ti.SetTextureSettings(settings);
        }

        /// <summary>Force re-import of all art (after regenerating art or changing the manifest).</summary>
        [MenuItem("Mahua Tree/Art/Reimport All Art", priority = 200)]
        public static void ReimportAll()
        {
            cached = null;
            var guids = AssetDatabase.FindAssets("t:Texture2D", new[] { "Assets/Art" });
            AssetDatabase.StartAssetEditing();
            try
            {
                foreach (var g in guids)
                    AssetDatabase.ImportAsset(AssetDatabase.GUIDToAssetPath(g), ImportAssetOptions.ForceUpdate);
            }
            finally
            {
                AssetDatabase.StopAssetEditing();
            }
            Debug.Log($"Mahua Tree: re-imported {guids.Length} art textures.");
        }
    }
}
