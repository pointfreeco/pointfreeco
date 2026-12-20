import Foundation

extension Episode {
  public static let ep391_clocks2 = Episode(
    blurb: """
      Our immediate clock is not so "immediate," but let's change that. We will figure out where \
      some unwanted suspension points are leaking into the system and how we can squash them down \
      with the help of a new protocol, an underscored attribute, and a little determination.
      """,
    codeSampleDirectory: "0391-clocks2-pt2",
    exercises: _exercises,
    id: 391,
    length: 29 * 60 + 50,
    permission: .subscriberOnly,
    publishedAt: yearMonthDayFormatter.date(from: "2026-12-21")!,
    references: [
    ],
    sequence: 391,
    socialImage: nil,
    subtitle: "Immediate Clocks",
    title: "Designing for Isolation 3",
    trailerVideo: Video(
      bytesLength: 41_700_000,
      downloadUrls: .s3(
        hd1080: "0391-trailer-1080p-24d052e11d5a42428cef6a1a86edec40",
        hd720: "0391-trailer-1080p-24d052e11d5a42428cef6a1a86edec40",
        sd540: "0391-trailer-1080p-24d052e11d5a42428cef6a1a86edec40"
      ),
      id: "e0bcde44c04c99cc4fa0f74190c3b66a"
    )
  )
}

private let _exercises: [Episode.Exercise] = [
  // TODO
]
