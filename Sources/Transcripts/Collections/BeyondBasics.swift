extension Episode.Collection {
  public static let beyondBasics = Self(
    blurb: #"""
      The Swift language has grown over the years and become more and more powerful. It now boosts
      a comprehensive static type system (generics, existentials…), a suite of concurrency tools
      (actors, dynamic isolation…), and most recently even ownership capabilities (consuming,
      borrowing, non-copyable types…). In "Beyond Basics" we will focus on just one part of the 
      language in order to uncover the deep theory behind that feature as well as provide
      concrete advice for writing real-world code.
      """#,
    sections: [
      .isolation,
      .designingForIsolation,
      .designingForIsolationNotifications,
      .designingForIsolationClocks,
    ],
    title: "Beyond Basics"
  )
}

extension Episode.Collection.Section {
  static let designingForIsolation = Self(
    alternateSlug: "designing-for-isolation",
    blurb: #"""
      It is time to take everything we have learned about isolation and put it into practice in a
      real-world code base. We will build the reimagined [ComposableArchitecture] `Store` from
      scratch and show the benefits that come from strictly controlling isolation through every
      layer of the library.
      
      [ComposableArchitecture]: https://github.com/pointfreeco/swift-composable-architecture
      """#,
    coreLessons: [
      .init(episode: .ep380_isolationDesign),
      .init(episode: .ep381_isolationDesign),
      .init(episode: .ep382_isolationDesign),
      .init(episode: .ep383_isolationDesign),
      .init(episode: .ep384_isolationDesign),
    ],
    isFinished: true,
    isHidden: false,
    related: [],
    title: "Nonisolated core, isolated shell",
    whereToGoFromHere: nil
  )

  static let designingForIsolationClocks = Self(
    alternateSlug: nil,
    blurb: #"""
      Time-based asynchrony is notoriously difficult to test in Swift. The moment you introduce
      a `Task.sleep` you subject yourself to slow, flakey tests, and our open source
      [test clocks] never quite worked as well as we hoped. We will apply all of the modern,
      advanced tricks of Swift isolation and concurrency to finally build 100% deterministic
      test clocks that allow us to instantly assert on how time affects our feature code.

      [test clocks]: https://github.com/pointfreeco/swift-clocks
      """#,
    coreLessons: [
      .init(episode: .ep390_clocks2)
    ],
    isFinished: false,
    isHidden: false,
    related: [],
    title: "Designing for Isolation: Clocks",
    whereToGoFromHere: nil
  )

  static let designingForIsolationNotifications = Self(
    alternateSlug: nil,
    blurb: #"""
      We take a look at `NotificationCenter` on Apple platforms, which is decades old, as well 
      as the revamped notifications API in Swift 6.2. Each set of tools has their pros and cons, 
      and we will show that through a clever use of isolation in Swift we can build an alternative 
      API that has most of the pros with almost none of the cons.
      """#,
    coreLessons: [
      .init(episode: .ep385_notifications),
      .init(episode: .ep386_notifications),
      .init(episode: .ep387_notifications),
      .init(episode: .ep388_notifications),
      .init(episode: .ep389_notifications),
    ],
    isFinished: true,
    isHidden: false,
    related: [],
    title: "Designing for Isolation: Notifications",
    whereToGoFromHere: nil
  )

  static let isolation = Self(
    alternateSlug: nil,
    blurb: #"""
      Isolation is a static, compiler guarantee that a portion of code is free from data 
      races, which manifests itself as data corruption or runtime crashes. The primary tool 
      for creating isolation domains is Swift actors, but when dealt with incorrectly they 
      can lead to a proliferation of asynchrony in code that would otherwise not need to be 
      asynchronous. By leveraging some of Swift's most advanced tools we can squash 
      unnecessary suspension points, and write safe, synchronous, lock-free code.
      """#,
    coreLessons: [
      .init(episode: .ep357_isolation),
      .init(episode: .ep358_isolation),
      .init(episode: .ep359_isolation),
      .init(episode: .ep360_isolation),
      .init(episode: .ep361_isolation),
      .init(episode: .ep362_isolation),
      .init(episode: .ep363_isolation),
      .init(episode: .ep364_isolation),
      .init(episode: .ep365_isolation),
      .init(episode: .ep366_isolation),
      .init(episode: .ep367_isolation),
      .init(episode: .ep368_isolation),
      .init(episode: .ep369_isolation),
    ],
    isFinished: true,
    isHidden: false,
    related: [],
    title: "Isolation",
    whereToGoFromHere: nil
  )
}
