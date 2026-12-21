import Foundation

extension BlogPost {
  public static let post0245_EndOfYearSale = Self(
    author: .pointfree,
    blurb: """
      A Point-Free membership is more than videos. You also get skill documents for your AI tools, \
      full-text search across every episode, and, with Max, early access to our libraries. Save 25% \
      on your first year.
      """,
    coverImage:
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/5bae4cd4-eed4-452e-9e5a-55ac84c7c000/public",
    hidden: .yes,
    hideFromSlackRSS: true,
    id: 245,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-29")!,
    title: "End-of-year sale: 25% off Point-Free"
  )
}
