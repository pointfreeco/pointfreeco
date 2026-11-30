import Foundation

extension Episode {
  public static let ep389_notifications = Episode(
    blurb: """
      We finally implement the correct version of async message posting. We employ a clever use \
      of isolation in Swift to guarantee that by the time posting has finished, \
      all listeners have been notified and allowed to execute their work.
      """,
    codeSampleDirectory: "0389-notifications-pt5",
    exercises: _exercises,
    id: 389,
    length: 29 * 60 + 5,
    permission: .subscriberOnly,
    publishedAt: yearMonthDayFormatter.date(from: "2026-11-30")!,
    references: [
    ],
    sequence: 389,
    socialImage: nil,
    subtitle: "Isolated notifications",
    title: "Designing for Isolation 2",
    trailerVideo: Video(
      bytesLength: 39_907_668,
      downloadUrls: .s3(
        hd1080: "0389-trailer-1080p-a6ac2a78be3542d7b2c437ccb179b746",
        hd720: "0389-trailer-1080p-a6ac2a78be3542d7b2c437ccb179b746",
        sd540: "0389-trailer-1080p-a6ac2a78be3542d7b2c437ccb179b746"
      ),
      id: "9a4ffca52c6a39af28ab048fc5066a26"
    )
  )
}

private let _exercises: [Episode.Exercise] = [
  // TODO
]
