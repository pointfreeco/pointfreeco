import Foundation

extension BlogPost {
  public static let post0247_EndOfYearSale = Self(
    author: .pointfree,
    blurb: """
      Our end-of-year sale ends soon. Save 25% on the first year of a new Point-Free membership, \
      including Point-Free Max and 1 year gifts.
      """,
    coverImage:
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/5bae4cd4-eed4-452e-9e5a-55ac84c7c000/public",
    hidden: .noUntil(yearMonthDayFormatter.date(from: "2027-01-05")!),
    hideFromSlackRSS: true,
    id: 247,
    publishedAt: yearMonthDayFormatter.date(from: "2027-01-02")!,
    title: "Last call: 25% off Point-Free"
  )
}
