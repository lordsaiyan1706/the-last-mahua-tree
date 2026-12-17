using MahuaTree.Core;
using UnityEngine;

namespace MahuaTree.Audio
{
    /// <summary>
    /// A looping sound tied to a place (a stream, wind in bamboo). Its volume rises as the
    /// camera approaches and it pans with the camera's horizontal offset.
    /// </summary>
    [RequireComponent(typeof(AudioSource))]
    public sealed class AmbientEmitter : MonoBehaviour
    {
        [Range(0f, 1f)] public float volume = 0.5f;
        [Tooltip("Full volume inside this distance from the camera.")] public float innerRadius = 4f;
        [Tooltip("Silent beyond this distance.")] public float outerRadius = 16f;

        AudioSource source;

        void Awake()
        {
            source = GetComponent<AudioSource>();
            source.loop = true;
            source.playOnAwake = false;
            source.spatialBlend = 0f;
            source.volume = 0f;
        }

        void Start()
        {
            if (source.clip != null) source.Play();
        }

        void Update()
        {
            var cam = Camera.main;
            if (cam == null || source.clip == null) return;
            Vector2 delta = (Vector2)transform.position - (Vector2)cam.transform.position;
            float k = 1f - Mathf.InverseLerp(innerRadius, outerRadius, delta.magnitude);
            float setting = GameManager.Instance != null ? GameManager.Instance.Settings.sfxVolume : 1f;
            source.volume = volume * k * k * setting;
            source.panStereo = Mathf.Clamp(delta.x / 12f, -1f, 1f) * 0.5f;
        }
    }
}
