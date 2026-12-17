namespace MahuaTree.Gameplay
{
    /// <summary>
    /// Anything a <see cref="SwitchSource"/> (lever, pressure plate, pattern shrine) can drive:
    /// gates, root bridges, moving platforms.
    /// </summary>
    public interface ISwitchable
    {
        /// <param name="on">New state.</param>
        /// <param name="instant">Skip animation (restoring a saved state when the scene loads).</param>
        void SetSwitched(bool on, bool instant);
    }
}
