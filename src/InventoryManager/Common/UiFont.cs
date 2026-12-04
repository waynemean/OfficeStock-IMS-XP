using System;
using System.Drawing;
using System.Drawing.Text;

namespace InventoryManager.Common
{
    /// <summary>
    /// XP 兼容字体创建：启动时只探测一次系统字体，缺失微软雅黑时回退到宋体。
    /// </summary>
    internal static class UiFont
    {
        private static readonly string FamilyName;
        private static readonly bool UsesFallback;

        static UiFont()
        {
            string family = "微软雅黑";
            bool fallback = false;
            try
            {
                using (InstalledFontCollection installed = new InstalledFontCollection())
                {
                    bool found = false;
                    foreach (FontFamily item in installed.Families)
                    {
                        if (string.Equals(item.Name, family, StringComparison.OrdinalIgnoreCase))
                        {
                            found = true;
                            break;
                        }
                    }
                    if (!found)
                    {
                        family = "宋体";
                        fallback = true;
                    }
                }
            }
            catch
            {
                family = "宋体";
                fallback = true;
            }
            FamilyName = family;
            UsesFallback = fallback;
        }

        public static string SafeFamilyName { get { return FamilyName; } }

        public static bool IsFallback { get { return UsesFallback; } }

        public static Font Create(float size, FontStyle style = FontStyle.Regular)
        {
            try
            {
                return new Font(FamilyName, size, style);
            }
            catch
            {
                try
                {
                    return new Font(FontFamily.GenericSansSerif, size, style);
                }
                catch
                {
                    return SystemFonts.DefaultFont;
                }
            }
        }
    }
}
