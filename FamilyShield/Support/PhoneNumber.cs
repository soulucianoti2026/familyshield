namespace FamilyShield.Support;

public static class PhoneNumber
{
    // Celular brasileiro com DDD, com ou sem máscara: (47) 99123-4567.
    public const string Pattern = @"^\(?\d{2}\)?\s?9\d{4}-?\d{4}$";

    // O banco guarda só dígitos; a máscara é do app.
    public static string Normalize(string value) => new(value.Where(char.IsDigit).ToArray());
}
