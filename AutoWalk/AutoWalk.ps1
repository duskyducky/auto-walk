# AutoWalk.ps1 - holds the W key for you so you keep walking forward.
# F6 = start/stop walking    F7 = quit
# Uses hardware scan codes, so it works in most games (not just text boxes).

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class KeySender {
    [StructLayout(LayoutKind.Sequential)]
    struct MOUSEINPUT { public int dx, dy; public uint mouseData, dwFlags, time; public IntPtr dwExtraInfo; }
    [StructLayout(LayoutKind.Sequential)]
    struct KEYBDINPUT { public ushort wVk, wScan; public uint dwFlags, time; public IntPtr dwExtraInfo; }
    [StructLayout(LayoutKind.Explicit)]
    struct InputUnion {
        [FieldOffset(0)] public MOUSEINPUT mi;
        [FieldOffset(0)] public KEYBDINPUT ki;
    }
    [StructLayout(LayoutKind.Sequential)]
    struct INPUT { public uint type; public InputUnion u; }

    [DllImport("user32.dll", SetLastError = true)]
    static extern uint SendInput(uint n, INPUT[] inputs, int size);
    [DllImport("user32.dll")]
    public static extern short GetAsyncKeyState(int vKey);

    const ushort SCAN_W = 0x11;
    const uint KEYEVENTF_KEYUP = 0x0002;
    const uint KEYEVENTF_SCANCODE = 0x0008;

    static void Send(bool up) {
        INPUT[] i = new INPUT[1];
        i[0].type = 1; // keyboard
        i[0].u.ki.wVk = 0;
        i[0].u.ki.wScan = SCAN_W;
        i[0].u.ki.dwFlags = KEYEVENTF_SCANCODE | (up ? KEYEVENTF_KEYUP : 0);
        SendInput(1, i, Marshal.SizeOf(typeof(INPUT)));
    }
    public static void Down() { Send(false); }
    public static void Up()   { Send(true); }
}
"@

$VK_F6 = 0x75
$VK_F7 = 0x76
$walking = $false
$f6Was = $false

Write-Host "AutoWalk ready." -ForegroundColor Cyan
Write-Host "  F6 = start/stop walking (W held)"
Write-Host "  F7 = quit"
Write-Host "Click into your game, then press F6."

try {
    while ($true) {
        $f6 = ([KeySender]::GetAsyncKeyState($VK_F6) -band 0x8000) -ne 0
        if ($f6 -and -not $f6Was) {
            $walking = -not $walking
            if ($walking) { Write-Host "Walking: ON"  -ForegroundColor Green }
            else { [KeySender]::Up(); Write-Host "Walking: OFF" -ForegroundColor Yellow }
        }
        $f6Was = $f6

        if (([KeySender]::GetAsyncKeyState($VK_F7) -band 0x8000) -ne 0) { break }

        # Re-send key-down regularly so the game keeps seeing W held
        if ($walking) { [KeySender]::Down() }

        Start-Sleep -Milliseconds 30
    }
}
finally {
    [KeySender]::Up()   # always release W on exit
    Write-Host "Stopped. W released." -ForegroundColor Cyan
}
