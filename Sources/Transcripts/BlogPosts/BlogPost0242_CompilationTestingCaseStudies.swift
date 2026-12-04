import Foundation

extension BlogPost {
  public static let post0242_compilationTestingCaseStudies = Self(
    author: .pointfree,
    blurb: """
      A few ways we are using CompilationTesting across the Point-Free ecosystem: capturing \
      complicated overload resolution behavior, documenting code that should compile but doesn't \
      yet, and getting even more test coverage on our macros.
      """,
    coverImage:
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/ac958cd6-f44e-4dd4-0c24-7e5ca7559700/public",
    hidden: .no,
    hideFromSlackRSS: false,
    id: 242,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-09")!,
    title: "CompilationTesting Case Studies"
  )
}
