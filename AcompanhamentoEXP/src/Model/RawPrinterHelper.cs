using System;
using System.Drawing.Printing;
using System.Runtime.InteropServices;

public class RawPrinterHelper
{
    [DllImport("winspool.Drv", EntryPoint = "OpenPrinterA", SetLastError = true, CharSet = CharSet.Ansi, ExactSpelling = true, CallingConvention = CallingConvention.StdCall)]
    public static extern bool OpenPrinter(string szPrinter, out IntPtr hPrinter, IntPtr pd);

    [DllImport("winspool.Drv", EntryPoint = "ClosePrinter", SetLastError = true, ExactSpelling = true, CallingConvention = CallingConvention.StdCall)]
    public static extern bool ClosePrinter(IntPtr hPrinter);

    [DllImport("winspool.Drv", EntryPoint = "StartDocPrinterA", SetLastError = true, CharSet = CharSet.Ansi, ExactSpelling = true, CallingConvention = CallingConvention.StdCall)]
    public static extern bool StartDocPrinter(IntPtr hPrinter, int level, [In] ref DOCINFOA di);

    [DllImport("winspool.Drv", EntryPoint = "EndDocPrinter", SetLastError = true, ExactSpelling = true, CallingConvention = CallingConvention.StdCall)]
    public static extern bool EndDocPrinter(IntPtr hPrinter);

    [DllImport("winspool.Drv", EntryPoint = "StartPagePrinter", SetLastError = true, ExactSpelling = true, CallingConvention = CallingConvention.StdCall)]
    public static extern bool StartPagePrinter(IntPtr hPrinter);

    [DllImport("winspool.Drv", EntryPoint = "EndPagePrinter", SetLastError = true, ExactSpelling = true, CallingConvention = CallingConvention.StdCall)]
    public static extern bool EndPagePrinter(IntPtr hPrinter);

    [DllImport("winspool.Drv", EntryPoint = "WritePrinter", SetLastError = true, ExactSpelling = true, CallingConvention = CallingConvention.StdCall)]
    public static extern bool WritePrinter(IntPtr hPrinter, IntPtr pBytes, int dwCount, out int dwWritten);

    [DllImport("winspool.Drv", EntryPoint = "GetPrinterA", SetLastError = true, CharSet = CharSet.Ansi, ExactSpelling = true, CallingConvention = CallingConvention.StdCall)]
    public static extern bool GetPrinter(IntPtr hPrinter, int level, IntPtr pPrinter, int cbBuf, out int pcbNeeded);

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
    public struct DOCINFOA
    {
        [MarshalAs(UnmanagedType.LPStr)]
        public string pDocName;
        [MarshalAs(UnmanagedType.LPStr)]
        public string pOutputFile;
        [MarshalAs(UnmanagedType.LPStr)]
        public string pDataType;
    }

    //public static bool SendStringToPrinter(string szPrinterName, string szString)
    //{
    //    IntPtr pBytes;
    //    IntPtr hPrinter;
    //    DOCINFOA di = new DOCINFOA();
    //    int dwCount = szString.Length;
    //    int dwWritten = 0;

    //    di.pDocName = "Etiqueta";
    //    di.pDataType = "RAW";

    //    pBytes = Marshal.StringToCoTaskMemAnsi(szString);

    //    bool bSuccess = OpenPrinter(szPrinterName.Normalize(), out hPrinter, IntPtr.Zero);
    //    if (bSuccess)
    //    {
    //        if (StartDocPrinter(hPrinter, 1, ref di))
    //        {
    //            if (StartPagePrinter(hPrinter))
    //            {
    //                bSuccess = WritePrinter(hPrinter, pBytes, dwCount, out dwWritten);
    //                EndPagePrinter(hPrinter);
    //            }
    //            EndDocPrinter(hPrinter);
    //        }
    //        ClosePrinter(hPrinter);
    //    }

    //    Marshal.FreeCoTaskMem(pBytes);
    //    return bSuccess;
    //}

    public static bool SendStringToPrinter(string szPrinterName, string szString)
    {
        // 1. Converte a string C# para um array de bytes UTF-8 real
        return SendBytesToPrinter(szPrinterName, System.Text.Encoding.UTF8.GetBytes(szString));
    }

    //[2026-10-05 - RONALDO FAJAN] Envio de bytes ja codificados (a etiqueta EPL vai em DOS 850,
    //nao em UTF-8). O SendStringToPrinter passou a usar este metodo.
    public static bool SendBytesToPrinter(string szPrinterName, byte[] utf8Bytes)
    {
        IntPtr pBytes;
        IntPtr hPrinter;
        DOCINFOA di = new DOCINFOA();

        // 2. O dwCount DEVE ser o tamanho do array de bytes, não o length da string
        int dwCount = utf8Bytes.Length;
        int dwWritten = 0;

        di.pDocName = "Etiqueta";
        di.pDataType = "RAW";

        // 3. Aloca memória para os bytes brutos (RAW)
        pBytes = Marshal.AllocCoTaskMem(dwCount);
        Marshal.Copy(utf8Bytes, 0, pBytes, dwCount);

        bool bSuccess = OpenPrinter(szPrinterName.Normalize(), out hPrinter, IntPtr.Zero);
        if (bSuccess)
        {
            if (StartDocPrinter(hPrinter, 1, ref di))
            {
                if (StartPagePrinter(hPrinter))
                {
                    // Envia os bytes UTF-8 brutos para a impressora
                    bSuccess = WritePrinter(hPrinter, pBytes, dwCount, out dwWritten);
                    EndPagePrinter(hPrinter);
                }
                EndDocPrinter(hPrinter);
            }
            ClosePrinter(hPrinter);
        }

        Marshal.FreeCoTaskMem(pBytes);
        return bSuccess;
    }

    //[2026-10-05 - RONALDO FAJAN] Nome do driver da fila (PRINTER_INFO_2.pDriverName).
    //Funciona para fila local e para impressora compartilhada em rede. "" se nao conseguir ler.
    public static string GetDriverName(string szPrinterName)
    {
        IntPtr hPrinter;
        if (string.IsNullOrWhiteSpace(szPrinterName) || !OpenPrinter(szPrinterName.Normalize(), out hPrinter, IntPtr.Zero))
            return "";

        string driver = "";
        try
        {
            int needed;
            GetPrinter(hPrinter, 2, IntPtr.Zero, 0, out needed);
            if (needed > 0)
            {
                IntPtr buf = Marshal.AllocHGlobal(needed);
                try
                {
                    if (GetPrinter(hPrinter, 2, buf, needed, out needed))
                    {
                        //PRINTER_INFO_2: pServerName, pPrinterName, pShareName, pPortName, pDriverName...
                        IntPtr pDriver = Marshal.ReadIntPtr(buf, 4 * IntPtr.Size);
                        driver = Marshal.PtrToStringAnsi(pDriver) ?? "";
                    }
                }
                finally
                {
                    Marshal.FreeHGlobal(buf);
                }
            }
        }
        finally
        {
            ClosePrinter(hPrinter);
        }
        return driver;
    }

    //[2026-10-05 - RONALDO FAJAN] A impressora fala EPL2 (e nao ZPL)?
    //Zebra LP/TLP 28xx sem "-Z" (ex.: TLP2844 da FB Cromo) so entende EPL: ZPL enviado a ela nao
    //imprime nada. Decide pelo driver da fila e, na falta dele, pelo nome da impressora.
    //Drivers ZDesigner: "ZDesigner TLP 2844" = EPL, "ZDesigner TLP 2844-Z" = ZPL,
    //"ZDesigner GC420t (EPL)" = EPL.
    public static bool UsaEPL(string szPrinterName)
    {
        string texto = (GetDriverName(szPrinterName) + " | " + (szPrinterName ?? "")).ToUpperInvariant();

        if (texto.Contains("EPL"))
            return true;
        if (texto.Contains("ZPL"))
            return false;

        return System.Text.RegularExpressions.Regex.IsMatch(texto, @"\bT?LP ?28\d\d(?!\s*-?\s*Z)");
    }
}
