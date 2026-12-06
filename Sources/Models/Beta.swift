public struct Beta {
  public var title: String
  public var blurb: String
  public var imageURL: String
  public var publicURL: String?
  public var repo: String
  public var skillName: String

  public var repoURL: String {
    "https://github.com/pointfreeco/\(repo)"
  }

  public static var allSkillNames: Set<String> {
    Set(all.map(\.skillName))
  }

  public static let all: [Beta] = [
    Beta(
      title: "ComposableArchitecture 2.0",
      blurb: """
        A ground-up reimagining of the ComposableArchitecture. Simpler, faster, \
        and more flexible, while keeping the same principles of testability and \
        composability that make the ComposableArchitecture great. \
        [Read more →](/blog/posts/206-beta-preview-composablearchitecture-2-0)
        """,
      imageURL:
        "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/cf5ce39b-dba6-42ad-e63b-8b43a838d800/public",
      repo: "TCA26",
      skillName: "composable-architecture-2"
    ),
  ]

  public static let graduated: [Beta] = [
    Beta(
      title: "CompilationTesting",
      blurb: """
        Test the Swift compiler's diagnostics on snippets of Swift code. Snapshot errors, \
        warnings, and fix-its inline to protect your library's compile-time guarantees.
        """,
      imageURL:
        "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/15b20685-fa27-4d54-d02e-d58cd92f3600/public",
      publicURL: "https://github.com/pointfreeco/swift-compilation-testing",
      repo: "swift-compilation-testing",
      skillName: "compilation-testing"
    ),
    Beta(
      title: "LazyState",
      blurb: """
        A macro for dynamically and lazily creating SwiftUI state based on parameters passed from \
        the outside, a much needed tool still not provided by Apple.
        """,
      imageURL:
        "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/b1189a85-a5ed-49bc-5b6f-5a2394b7d800/public",
      publicURL: "https://github.com/pointfreeco/swiftui-lazy-state",
      repo: "swiftui-lazy-state",
      skillName: "lazy-state"
    ),
    Beta(
      title: "DebugSnapshots",
      blurb: """
        A tool for exhaustively testing non-equatable types and reference types. Capture and \
        compare snapshots of your app's state in a human-readable format, making it easy to catch \
        unexpected changes.
        """,
      imageURL:
        "https://imagedelivery.net/6_EEbfI_pxOPJCtc6OUKCg/2b4c6522-30c7-4036-f9ed-c938f3935200/public",
      publicURL: "https://github.com/pointfreeco/swift-debug-snapshots",
      repo: "swift-debug-snapshots",
      skillName: "debug-snapshots"
    ),
  ]
}
