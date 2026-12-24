namespace DemoMVC.Models;

public sealed record ExcelImportViewModel(
    IReadOnlyList<string> TableNames,
    IReadOnlyDictionary<string, string> TableDisplayNames);
