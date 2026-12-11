using System;
using System.Runtime.InteropServices;
using System.Threading;

class AutoWalk
{
    [StructLayout(LayoutKind.Sequential)]
    struct MOUSEINPUT { public int dx, dy; public uint mouseData, dwFlags, time; public IntPtr dwExtraInfo; }
    [StructLayout(LayoutKind.Sequential)]
    struct KEYBDINPUT { public ushort wVk, wScan; public uint dwFlags, time; public IntPtr dwExtraInfo; }
    [StructLayout(LayoutKind.Explicit)]
    struct InputUnion
    {
        [FieldOffset(0)] public MOUSEINPUT mi;
        [FieldOffset(0)] public KEYBDINPUT ki;
    }
    [StructLayout(LayoutKind.Sequential)]
    struct INPUT { public uint type; public InputUnion u; }

    [DllImport("user32.dll", SetLastError = true)]
    static extern uint SendInput(uint n, INPUT[] inputs, int size);
    [DllImport("user32.dll")]
    static extern short GetAsyncKeyState(int vKey);

    const ushort SCAN_W = 0x11;
    const uint KEYEVENTF_KEYUP = 0x0002;
    const uint KEYEVENTF_SCANCODE = 0x0008;

    static void SendW(bool up)
    {
        INPUT[] i = new INPUT[1];
        i[0].type = 1;
        i[0].u.ki.wVk = 0;
        i[0].u.ki.wScan = SCAN_W;
        i[0].u.ki.dwFlags = KEYEVENTF_SCANCODE | (up ? KEYEVENTF_KEYUP : 0);
        SendInput(1, i, Marshal.SizeOf(typeof(INPUT)));
    }

    static bool Pressed(int vk) { return (GetAsyncKeyState(vk) & 0x8000) != 0; }

    static void Main()
    {
        Console.Title = "AutoWalk";
        Console.WriteLine("AutoWalk ready.");
        Console.WriteLine("  F6 = start/stop walking (holds W)");
        Console.WriteLine("  F7 = quit");
        Console.WriteLine("Click into your game, then press F6.");

        bool walking = false, f6Was = false;
        try
        {
            while (true)
            {
                bool f6 = Pressed(0x75);
                if (f6 && !f6Was)
                {
                    walking = !walking;
                    if (walking) Console.WriteLine("Walking: ON");
                    else { SendW(true); Console.WriteLine("Walking: OFF"); }
                }
                f6Was = f6;

                if (Pressed(0x76)) break;
                if (walking) SendW(false);
                Thread.Sleep(30);
            }
        }
        finally
        {
            SendW(true);
            Console.WriteLine("Stopped. W released.");
        }
    }
}
