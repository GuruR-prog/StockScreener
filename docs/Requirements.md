# Finance App – Requirements (Stage 1)

## Source of truth
Derived from `Conditions.xlsx`.

## Core user story
As a retail investor, I can enter a stock ticker and get a quick verdict based on Minervini-style trend, strength, growth, and quality checks.

## Screening criteria from spreadsheet

| Category | Filter | Target |
|---|---|---|
| Price | Price | > $10 |
| Volume | Avg Volume | > 500K |
| Trend | Price above SMA50 | Yes |
| Trend | Price above SMA150 | Yes |
| Trend | Price above SMA200 | Yes |
| Trend | SMA50 > SMA150 | Yes |
| Trend | SMA150 > SMA200 | Yes |
| Strength | Performance (6M) | Top 20–30% |
| Strength | Performance (1Y) | Top 20–30% |
| Proximity | Distance from High | < 20–25% |
| Growth | EPS growth (YoY) | > 20–25% |
| Growth | Sales growth | > 15–20% |
| Quality | ROE | > 15% |
| Quality | Profit margin | Positive / strong |

## UX output labels
The app rates a ticker into one of three messages:
1. **"The creator of this App would buy this Stock"**
2. **"I wouldn't chase this, the ship as sailed, the returns maybe positive but maybe mediocre"**
3. **"I wouldn't spend time on this"**

## Initial scoring proposal (for mockup)
- Pass count >= 12/14 → label #1
- Pass count 8–11/14 → label #2
- Pass count <= 7/14 → label #3

## Data assumptions for next stage
- Real-time quote + volume + moving averages: free providers to evaluate (e.g., Alpha Vantage, Twelve Data, Finnhub free tier).
- Fundamentals (EPS growth, sales growth, ROE, margin) may come with delayed updates or API limits on free tiers.
- We should cache last successful response and show data timestamp.
