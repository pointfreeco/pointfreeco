import Foundation

extension BlogPost {
  public static let post0244_EndOfYearSale = Self(
    author: .pointfree,
    blurb: """
      Have some downtime this week? We put together a few series to binge over the holiday break, and \
      right now you can get access to all of them for 25% off the first year.
      """,
    coverImage:
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/5bae4cd4-eed4-452e-9e5a-55ac84c7c000/public",
    hidden: .yes,
    hideFromSlackRSS: true,
    id: 244,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-26")!,
    title: "What to watch over the holiday break"
  )
}
