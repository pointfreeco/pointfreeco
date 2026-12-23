import Foundation

extension BlogPost {
  public static let post0245_EndOfYearSale = Self(
    author: .pointfree,
    blurb: """
      Through the new year, we're offering 25% off the first year of a new Point-Free membership, \
      including Point-Free Max and 1 year gifts.
      """,
    coverImage:
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/5bae4cd4-eed4-452e-9e5a-55ac84c7c000/public",
    hidden: .noUntil(yearMonthDayFormatter.date(from: "2026-12-29")!),
    hideFromSlackRSS: true,
    id: 245,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-26")!,
    title: "End-of-year sale: 25% off your first year!"
  )
}
