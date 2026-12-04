using System;
using System.Globalization;

namespace InventoryManager.Common
{
    /// <summary>
    /// XP/.NET 4.0 兼容的日期字符串生成，避免 DateTime.ToString 自定义格式在 XP NLS 下抛异常。
    /// </summary>
    internal static class DateTimeHelper
    {
        public static string IsoSecond(DateTime value)
        {
            return IsoDate(value) + " " + Time(value, true);
        }

        public static string IsoMinute(DateTime value)
        {
            return IsoDate(value) + " " + Time(value, false);
        }

        public static string IsoDate(DateTime value)
        {
            return Four(value.Year) + "-" + Two(value.Month) + "-" + Two(value.Day);
        }

        public static string IsoMonthStart(DateTime value)
        {
            return IsoDate(new DateTime(value.Year, value.Month, 1));
        }

        public static string CompactDate(DateTime value)
        {
            return Four(value.Year) + Two(value.Month) + Two(value.Day);
        }

        public static string CompactMinute(DateTime value)
        {
            return CompactDate(value) + "_" + Two(value.Hour) + Two(value.Minute);
        }

        public static string CompactSecond(DateTime value)
        {
            return CompactMinute(value) + Two(value.Second);
        }

        private static string Time(DateTime value, bool withSecond)
        {
            string result = Two(value.Hour) + ":" + Two(value.Minute);
            return withSecond ? result + ":" + Two(value.Second) : result;
        }

        private static string Four(int value)
        {
            return value.ToString("0000", CultureInfo.InvariantCulture);
        }

        private static string Two(int value)
        {
            return value.ToString("00", CultureInfo.InvariantCulture);
        }
    }
}
