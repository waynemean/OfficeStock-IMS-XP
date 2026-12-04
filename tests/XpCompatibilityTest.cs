using System;
using System.Drawing;
using InventoryManager.Common;

internal static class XpCompatibilityTest
{
    private static int Main()
    {
        try
        {
            DateTime value = new DateTime(2026, 12, 4, 8, 5, 7);
            AssertEq("2026-12-04 08:05:07", DateTimeHelper.IsoSecond(value), "IsoSecond");
            AssertEq("2026-12-04 08:05", DateTimeHelper.IsoMinute(value), "IsoMinute");
            AssertEq("2026-12-04", DateTimeHelper.IsoDate(value), "IsoDate");
            AssertEq("2026-12-01", DateTimeHelper.IsoMonthStart(value), "IsoMonthStart");
            AssertEq("20261204", DateTimeHelper.CompactDate(value), "CompactDate");
            AssertEq("20261204_0805", DateTimeHelper.CompactMinute(value), "CompactMinute");
            AssertEq("20261204_080507", DateTimeHelper.CompactSecond(value), "CompactSecond");

            Console.WriteLine("SafeFontFamily=" + UiFont.SafeFamilyName);
            using (Font font = UiFont.Create(9f, FontStyle.Bold))
            {
                if (font == null) throw new Exception("UiFont.Create returned null.");
                if (font.Size <= 0) throw new Exception("UiFont.Create returned an invalid size.");
            }
            using (Font font = UiFont.Create(10f))
            {
                if (font == null) throw new Exception("UiFont.Create returned null.");
            }

            Console.WriteLine("XP COMPATIBILITY TEST OK: date formats and font fallback are stable.");
            return 0;
        }
        catch (Exception ex)
        {
            Console.WriteLine("XP COMPATIBILITY TEST FAILED: " + ex);
            return 1;
        }
    }

    private static void AssertEq(string expected, string actual, string name)
    {
        if (!string.Equals(expected, actual, StringComparison.Ordinal))
        {
            throw new Exception(name + ": expected [" + expected + "] but got [" + actual + "].");
        }
    }
}
