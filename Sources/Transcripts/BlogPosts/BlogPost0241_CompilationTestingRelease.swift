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
      "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/15b20685-fa27-4d54-d02e-d58cd92f3600/public",
    hidden: .no,
    hideFromSlackRSS: false,
    id: 241,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-07")!,
    title: "CompilationTesting 0.1: Now available to everyone"
  )
}
