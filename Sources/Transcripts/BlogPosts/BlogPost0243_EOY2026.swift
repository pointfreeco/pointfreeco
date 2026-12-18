import Foundation

extension BlogPost {
  public static let post0243_YearInReview2026 = Self(
    author: .pointfree,
    blurb: """
      Point-Free year in review: 42 episodes, 3 new open source libraries, The Point-Free Way, Beta \
      Previews, Office Hours, and a whole lot of isolation. We are also offering 25% off your first \
      year of Point-Free to celebrate!
      """,
    coverImage:
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/fd3c6413-596e-48bc-e97c-83b69e6a7200/public",
    hidden: .no,
    hideFromSlackRSS: false,
    id: 243,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-21")!,
    title: "2026 Year-in-Review"
  )
}
