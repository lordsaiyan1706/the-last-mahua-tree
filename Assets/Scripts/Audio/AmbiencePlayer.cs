using UnityEngine;

namespace MahuaTree.Audio
{
    /// <summary>Starts a scene's ambience bed (and optional music) when the scene starts.</summary>
    public sealed class AmbiencePlayer : MonoBehaviour
    {
        public AudioClip ambience;
        [Range(0f, 1f)] public float ambienceVolume = 0.55f;
        public AudioClip music;
        [Range(0f, 1f)] public float musicVolume = 0.6f;

        void Start()
        {
            AudioManager.SetAmbience(ambience, ambienceVolume);
            AudioManager.SetMusic(music, musicVolume);
        }
    }
}
