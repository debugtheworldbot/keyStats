using System;
using System.Windows;
using System.Windows.Media;
using Microsoft.Win32;

namespace KeyStats.Helpers;

public sealed class ThemeManager : IDisposable
{
    public static ThemeManager Instance { get; } = new();

    public bool IsDarkTheme { get; private set; }

    public event Action? ThemeChanged;

    private bool _initialized;
    private volatile bool _disposed;

    private ThemeManager() { }

    public void Initialize()
    {
        if (_initialized) return;
        _initialized = true;
        _disposed = false;

        IsDarkTheme = DetectSystemDarkTheme();
        ApplyTheme();

        SystemEvents.UserPreferenceChanged += OnUserPreferenceChanged;
    }

    public void Dispose()
    {
        _disposed = true;
        SystemEvents.UserPreferenceChanged -= OnUserPreferenceChanged;
    }

    private void OnUserPreferenceChanged(object sender, UserPreferenceChangedEventArgs e)
    {
        if (_disposed || e.Category != UserPreferenceCategory.General) return;

        var dispatcher = Application.Current?.Dispatcher;
        if (dispatcher == null || dispatcher.HasShutdownStarted || dispatcher.HasShutdownFinished) return;

        dispatcher.BeginInvoke(new Action(() =>
        {
            if (_disposed) return;

            var isDark = DetectSystemDarkTheme();
            if (isDark == IsDarkTheme) return;

            IsDarkTheme = isDark;
            ApplyTheme();
            ThemeChanged?.Invoke();
        }));
    }

    private static bool DetectSystemDarkTheme()
    {
        try
        {
            using var key = Registry.CurrentUser.OpenSubKey(
                @"SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize");
            var value = key?.GetValue("AppsUseLightTheme");
            if (value is int intVal)
                return intVal == 0;
        }
        catch
        {
            // Fall back to light theme on error.
        }
        return false;
    }

    private void ApplyTheme()
    {
        var res = Application.Current?.Resources;
        if (res == null) return;

        if (IsDarkTheme)
            ApplyDarkTheme(res);
        else
            ApplyLightTheme(res);
    }

    private static void ApplyLightTheme(ResourceDictionary res)
    {
        SetColor(res, "AccentColor", "#0067C0");
        SetColor(res, "AccentLightColor", "#60CDFF");
        SetColor(res, "TextPrimaryColor", "#1A1A1A");
        SetColor(res, "TextSecondaryColor", "#4A4A4A");
        SetColor(res, "TextTertiaryColor", "#8A8A8A");
        SetColor(res, "SurfaceColor", "#FAFAFA");
        SetColor(res, "WindowSurfaceColor", "#B8FAFAFA");
        SetColor(res, "CardColor", "#D9F2F2F2");
        SetColor(res, "FloatingStatsSurfaceColor", "#A8FAFAFA");
        SetColor(res, "TrayPopupBorderColor", "#20000000");
        SetColor(res, "TrayBackdropTintColor", "#B8FAFAFA");
        SetColor(res, "DividerColor", "#E5E5E5");
        SetColor(res, "SubtleFillColor", "#A8FFFFFF");
        SetColor(res, "SubtleHoverColor", "#12000000");
        SetColor(res, "SuccessColor", "#1E9E4A");
        SetColor(res, "WarningColor", "#F9A825");
        SetColor(res, "DangerColor", "#C42B1C");
        SetColor(res, "StatusNeutralColor", "#8A8A8A");

        SetBrush(res, "AccentBrush", "#0067C0");
        SetBrush(res, "AccentLightBrush", "#60CDFF");
        SetBrush(res, "TextPrimaryBrush", "#1A1A1A");
        SetBrush(res, "TextSecondaryBrush", "#4A4A4A");
        SetBrush(res, "TextTertiaryBrush", "#8A8A8A");
        SetBrush(res, "SurfaceBrush", "#FAFAFA");
        SetBrush(res, "WindowSurfaceBrush", "#B8FAFAFA");
        SetBrush(res, "CardBrush", "#D9F2F2F2");
        SetBrush(res, "FloatingStatsSurfaceBrush", "#A8FAFAFA");
        SetBrush(res, "TrayPopupBorderBrush", "#20000000");
        SetBrush(res, "TrayBackdropTintBrush", "#B8FAFAFA");
        SetBrush(res, "DividerBrush", "#E5E5E5");
        SetBrush(res, "SubtleFillBrush", "#A8FFFFFF");
        SetBrush(res, "SubtleHoverBrush", "#12000000");
        SetBrush(res, "SuccessBrush", "#1E9E4A");
        SetBrush(res, "WarningBrush", "#F9A825");
        SetBrush(res, "DangerBrush", "#C42B1C");
        SetBrush(res, "StatusNeutralBrush", "#8A8A8A");
        SetBrush(res, "ChartLineBrush", "#0067C0");
        SetBrush(res, "ChartFillBrush", "#200067C0");
        SetBrush(res, "AppStatsKeysBrush", "#0067C0");
        SetBrush(res, "AppStatsClicksBrush", "#1E9E4A");
        SetBrush(res, "AppStatsScrollBrush", "#E27A1A");
        SetBrush(res, "ContextMenuBackgroundBrush", "#F9F9F9");
        SetBrush(res, "MenuItemHoverBrush", "#0A000000");
        SetBrush(res, "ChartAreaBrush", "#15808080");
        SetBrush(res, "SegmentedSelectedBrush", "#FFFFFF");
    }

    private static void ApplyDarkTheme(ResourceDictionary res)
    {
        SetColor(res, "AccentColor", "#0078D4");
        SetColor(res, "AccentLightColor", "#60CDFF");
        SetColor(res, "TextPrimaryColor", "#FFFFFF");
        SetColor(res, "TextSecondaryColor", "#C5C5C5");
        SetColor(res, "TextTertiaryColor", "#8A8A8A");
        SetColor(res, "SurfaceColor", "#202020");
        SetColor(res, "WindowSurfaceColor", "#C8141414");
        SetColor(res, "CardColor", "#CC1A1A1A");
        SetColor(res, "FloatingStatsSurfaceColor", "#A8141414");
        SetColor(res, "TrayPopupBorderColor", "#33FFFFFF");
        SetColor(res, "TrayBackdropTintColor", "#A8202020");
        SetColor(res, "DividerColor", "#3D3D3D");
        SetColor(res, "SubtleFillColor", "#90161616");
        SetColor(res, "SubtleHoverColor", "#15FFFFFF");
        SetColor(res, "SuccessColor", "#49C779");
        SetColor(res, "WarningColor", "#FFB24A");
        SetColor(res, "DangerColor", "#FF6B5F");
        SetColor(res, "StatusNeutralColor", "#8A8A8A");

        SetBrush(res, "AccentBrush", "#0078D4");
        SetBrush(res, "AccentLightBrush", "#60CDFF");
        SetBrush(res, "TextPrimaryBrush", "#FFFFFF");
        SetBrush(res, "TextSecondaryBrush", "#C5C5C5");
        SetBrush(res, "TextTertiaryBrush", "#8A8A8A");
        SetBrush(res, "SurfaceBrush", "#202020");
        SetBrush(res, "WindowSurfaceBrush", "#C8141414");
        SetBrush(res, "CardBrush", "#CC1A1A1A");
        SetBrush(res, "FloatingStatsSurfaceBrush", "#A8141414");
        SetBrush(res, "TrayPopupBorderBrush", "#33FFFFFF");
        SetBrush(res, "TrayBackdropTintBrush", "#A8202020");
        SetBrush(res, "DividerBrush", "#3D3D3D");
        SetBrush(res, "SubtleFillBrush", "#90161616");
        SetBrush(res, "SubtleHoverBrush", "#15FFFFFF");
        SetBrush(res, "SuccessBrush", "#49C779");
        SetBrush(res, "WarningBrush", "#FFB24A");
        SetBrush(res, "DangerBrush", "#FF6B5F");
        SetBrush(res, "StatusNeutralBrush", "#8A8A8A");
        SetBrush(res, "ChartLineBrush", "#0078D4");
        SetBrush(res, "ChartFillBrush", "#200078D4");
        SetBrush(res, "AppStatsKeysBrush", "#2AA3FF");
        SetBrush(res, "AppStatsClicksBrush", "#49C779");
        SetBrush(res, "AppStatsScrollBrush", "#FFB24A");
        SetBrush(res, "ContextMenuBackgroundBrush", "#2C2C2C");
        SetBrush(res, "MenuItemHoverBrush", "#15FFFFFF");
        SetBrush(res, "ChartAreaBrush", "#20808080");
        SetBrush(res, "SegmentedSelectedBrush", "#3D3D3D");
    }

    private static void SetColor(ResourceDictionary res, string key, string hex)
    {
        var color = (Color)ColorConverter.ConvertFromString(hex);
        res[key] = color;
    }

    private static void SetBrush(ResourceDictionary res, string key, string hex)
    {
        var color = (Color)ColorConverter.ConvertFromString(hex);
        res[key] = new SolidColorBrush(color);
    }
}
