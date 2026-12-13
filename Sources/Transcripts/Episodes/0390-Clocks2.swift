import Foundation

extension Episode {
  public static let ep390_clocks2 = Episode(
    blurb: """
      We will apply all of the modern, advanced tricks of Swift isolation and concurrency to \
      finally build 100% deterministic test clocks and wrangle in the complexity of testing \
      time-based asynchrony. We'll start by familiarizing ourselves with the problem in a demo \
      timer app to see just how pernicious it is.
      """,
    codeSampleDirectory: "0390-clocks2-pt1",
    exercises: _exercises,
    id: 390,
    length: 37 * 60 + 58,
    permission: .subscriberOnly,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-14")!,
    references: [
    ],
    sequence: 390,
    socialImage: nil,
    subtitle: "Clocks",
    title: "Designing for Isolation 3",
    trailerVideo: Video(
      bytesLength: 87_700_000,
      downloadUrls: .s3(
        hd1080: "0390-trailer-1080p-a0d6bfb3df524a3aad9c72b4c9bae9e1",
        hd720: "0390-trailer-1080p-a0d6bfb3df524a3aad9c72b4c9bae9e1",
        sd540: "0390-trailer-1080p-a0d6bfb3df524a3aad9c72b4c9bae9e1"
      ),
      id: "fa0582e33e14e5e45857868e187717d1"
    )
  )
}

private let _exercises: [Episode.Exercise] = [
  // TODO
]
