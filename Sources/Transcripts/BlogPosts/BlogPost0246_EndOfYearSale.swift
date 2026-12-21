import Foundation

extension BlogPost {
  public static let post0246_EndOfYearSale = Self(
    author: .pointfree,
    blurb: """
      This is our last email about our end-of-year sale. Start 2027 with 25% off the first year of \
      Point-Free, and join us as we dive into clocks, ownership, and ComposableArchitecture 2.0.
      """,
    coverImage:
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/5bae4cd4-eed4-452e-9e5a-55ac84c7c000/public",
    hidden: .yes,
    hideFromSlackRSS: true,
    id: 246,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-31")!,
    title: "Last call: 25% off Point-Free"
  )
}
