using System.Text;
using System.Text.RegularExpressions;
using FamilyShield.Models;

namespace FamilyShield.Services;

public record RiskSignal(string Key, string Title, string? Detail);

public record RiskResult(int Score, RiskLevel Level, ScamType ScamType, string Headline, string Summary, List<RiskSignal> Signals);

public interface IRiskAnalysisService
{
    RiskResult AnalyzeMessage(string text);
    RiskResult AnalyzeLink(string url, string domain, string? messageText);
}

// Motor de risco: regras fixas em código. Os pesos são um ponto de partida que reproduz
// os exemplos das telas (92 e 88) e precisam ser calibrados. Nunca acessa o link recebido (evita SSRF).
public class RiskAnalysisService : IRiskAnalysisService
{
    private record Rule(string Key, string Title, int Weight, Regex Pattern);

    private static Regex Re(string pattern) =>
        new(pattern, RegexOptions.CultureInvariant | RegexOptions.Compiled, TimeSpan.FromSeconds(1));

    // Os padrões rodam sobre o texto sem acento e em minúsculas (ver Normalize).
    private static readonly Regex Urgency = Re(@"urgente|urgencia|agora|imediatamente|o quanto antes|em ate \d+ (minuto|hora)s?|rapido");
    private static readonly Regex Charge = Re(@"\bpix\b|boleto|\bpague\b|pagar|pagamento|taxa|transferencia|transferir|deposit");
    private static readonly Regex Delivery = Re(@"entrega|encomenda|pacote|correios|retid[ao]|rastre");

    private static readonly Rule[] MessageRules =
    [
        new("IdentityUnconfirmed", "Identidade não confirmada", 40,
            Re(@"troquei de numero|mudei de numero|novo numero|numero novo|meu numero mudou|sou eu")),
        new("PressureToAct", "Pressão para agir", 25, Urgency),
        new("UnexpectedRequest", "Pedido inesperado", 27, Charge),
    ];

    // Encurtadores escondem o destino real, que a API não consegue descobrir.
    private static readonly string[] Shorteners =
        ["bit.ly", "tinyurl.com", "t.co", "goo.gl", "ow.ly", "is.gd", "cutt.ly", "rebrand.ly", "shorturl.at", "tiny.cc"];

    private const int HiddenDestinationWeight = 50;
    private const int UrgencyAndChargeWeight = 38;

    public RiskResult AnalyzeMessage(string text)
    {
        var normalized = Normalize(text);
        var signals = new List<RiskSignal>();
        var score = 0;

        foreach (var rule in MessageRules)
        {
            var match = rule.Pattern.Match(normalized);
            if (!match.Success) continue;

            score += rule.Weight;
            signals.Add(new RiskSignal(rule.Key, rule.Title, Sentence(text, match)));
        }

        var scamType = signals.Any(s => s.Key == "IdentityUnconfirmed") ? ScamType.FakeRelative
            : signals.Count > 0 && Delivery.IsMatch(normalized) ? ScamType.FakeDelivery
            : ScamType.Unknown;

        return Build(AnalysisType.Message, score, scamType, signals);
    }

    public RiskResult AnalyzeLink(string url, string domain, string? messageText)
    {
        var signals = new List<RiskSignal>();
        var score = 0;

        if (Shorteners.Any(s => domain == s || domain.EndsWith("." + s)))
        {
            score += HiddenDestinationWeight;
            signals.Add(new RiskSignal("HiddenDestination", "Destino oculto", domain));
        }

        var normalized = Normalize(messageText ?? string.Empty);
        var urgency = Urgency.Match(normalized);
        if (urgency.Success && Charge.IsMatch(normalized))
        {
            score += UrgencyAndChargeWeight;
            signals.Add(new RiskSignal("UrgencyAndUnexpectedCharge", "Urgência e cobrança inesperada", Sentence(messageText!, urgency)));
        }

        var scamType = signals.Count > 0 && Delivery.IsMatch(normalized + " " + Normalize(url))
            ? ScamType.FakeDelivery
            : ScamType.Unknown;

        return Build(AnalysisType.Link, score, scamType, signals);
    }

    private static RiskResult Build(AnalysisType type, int rawScore, ScamType scamType, List<RiskSignal> signals)
    {
        var score = Math.Min(rawScore, 100);
        var level = score >= 70 ? RiskLevel.High : score >= 40 ? RiskLevel.Medium : RiskLevel.Low;
        var isLink = type == AnalysisType.Link;

        // Sem sinais, o texto nunca afirma que é seguro: um alvo não sinalizado também pode ser perigoso.
        var (headline, summary) = level switch
        {
            RiskLevel.High when isLink => ("Não abra este link.", "Há sinais fortes de golpe neste link. Não informe dados nem pague nada."),
            RiskLevel.High => ("Não pague por enquanto.", "Há sinais fortes de golpe. Confirme com a pessoa por outro canal antes de pagar ou responder."),
            RiskLevel.Medium when isLink => ("Desconfie deste link.", "Há alguns sinais de golpe. Na dúvida, não abra."),
            RiskLevel.Medium => ("Desconfie desta mensagem.", "Há alguns sinais de golpe. Confirme por outro canal antes de agir."),
            _ when isLink => ("Nenhum sinal conhecido neste link.", "Um link não sinalizado também pode ser perigoso. Na dúvida, não abra."),
            _ => ("Nenhum sinal conhecido.", "Isso não garante que a mensagem seja segura. Na dúvida, confirme por outro canal."),
        };

        return new RiskResult(score, level, scamType, headline, summary, signals);
    }

    // Minúsculas e sem acento, mantendo o MESMO tamanho do original: assim a posição de um
    // trecho achado no texto normalizado vale também para o texto original.
    private static string Normalize(string text)
    {
        var chars = new char[text.Length];
        for (var i = 0; i < text.Length; i++)
        {
            var c = char.ToLowerInvariant(text[i]);
            // Surrogates (emojis) não podem ser normalizados isoladamente.
            if (c > 127 && !char.IsSurrogate(c))
            {
                c = c.ToString().Normalize(NormalizationForm.FormD)[0];
            }
            chars[i] = c;
        }
        return new string(chars);
    }

    // A frase do texto original que contém o trecho achado, limitada a 120 caracteres.
    private static string Sentence(string original, Match match)
    {
        var start = original.LastIndexOfAny(['.', '!', '?', '\n'], Math.Max(match.Index - 1, 0));
        var end = original.IndexOfAny(['.', '!', '?', '\n'], match.Index + match.Length);
        var from = start < 0 || start >= match.Index ? 0 : start + 1;
        var to = end < 0 ? original.Length : end + 1;
        var sentence = original[from..to].Trim();
        return sentence.Length <= 120 ? sentence : sentence[..120];
    }
}
