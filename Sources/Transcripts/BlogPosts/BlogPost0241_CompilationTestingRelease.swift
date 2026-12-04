import Foundation

extension BlogPost {
  public static let post0241_compilationTestingRelease = Self(
    author: .pointfree,
    blurb: """
      CompilationTesting has graduated from Point-Free Beta Previews and is now available to \
      everyone as version 0.1. Write tests for code that should not compile, and snapshot the \
      compiler's errors, warnings, and fix-its directly in your test file.
      """,
    coverImage:
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/ac958cd6-f44e-4dd4-0c24-7e5ca7559700/public",
    hidden: .no,
    hideFromSlackRSS: false,
    id: 241,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-07")!,
    title: "CompilationTesting 0.1: Now available to everyone"
  )
}
