import HttpPipeline
import InlineSnapshotTesting
import Models
import PointFreeTestSupport
import XCTest

@testable import PointFree

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

final class SessionTests: TestCase {
  override func setUp() async throws {
    try await super.setUp()
    //SnapshotTesting.isRecording = true
  }

  @MainActor
  func testEncodable() async throws {
    var session: Session
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

    #if !os(Linux)
      // Can't run on Linux because of https://bugs.swift.org/browse/SR-11410
      await assertInlineSnapshot(of: Session(flash: nil, user: nil), as: .json(encoder)) {
        """
        {

        }
        """
      }
    #endif

    session = Session(
      flash: nil,
      user: .standard(User.ID(uuidString: "deadbeef-dead-beef-dead-beefdeadbeef")!)
    )
    await assertInlineSnapshot(of: session, as: .json(encoder)) {
      """
      {
        "userId" : "DEADBEEF-DEAD-BEEF-DEAD-BEEFDEADBEEF"
      }
      """
    }

    session = Session(
      flash: nil,
      user: .ghosting(
        ghosteeId: User.ID(uuidString: "00000000-dead-beef-dead-beefdeadbeef")!,
        ghosterId: User.ID(uuidString: "99999999-dead-beef-dead-beefdeadbeef")!
      )
    )
    await assertInlineSnapshot(of: session, as: .json(encoder)) {
      """
      {
        "user" : {
          "ghosteeId" : "00000000-DEAD-BEEF-DEAD-BEEFDEADBEEF",
          "ghosterId" : "99999999-DEAD-BEEF-DEAD-BEEFDEADBEEF"
        }
      }
      """
    }

    session = Session(
      flash: nil,
      issuedAt: .mock,
      user: .standard(User.ID(uuidString: "deadbeef-dead-beef-dead-beefdeadbeef")!)
    )
    await assertInlineSnapshot(of: session, as: .json(encoder)) {
      """
      {
        "issuedAt" : 539049600,
        "userId" : "DEADBEEF-DEAD-BEEF-DEAD-BEEFDEADBEEF"
      }
      """
    }
  }

  @MainActor
  func testDecodable() async throws {
    XCTAssertEqual(
      Session(flash: nil, user: nil),
      try JSONDecoder().decode(Session.self, from: Data("{}".utf8))
    )

    XCTAssertEqual(
      Session(
        flash: nil,
        user: .standard(
          User.ID(uuidString: "deadbeef-dead-beef-dead-beefdeadbeef")!)
      ),
      try JSONDecoder().decode(
        Session.self,
        from: Data(#"{"user":{"userId":"DEADBEEF-DEAD-BEEF-DEAD-BEEFDEADBEEF"}}"#.utf8)
      )
    )

    XCTAssertEqual(
      Session(
        flash: nil,
        user: .standard(
          User.ID(uuidString: "deadbeef-dead-beef-dead-beefdeadbeef")!)
      ),
      try JSONDecoder().decode(
        Session.self,
        from: Data(#"{"userId":"DEADBEEF-DEAD-BEEF-DEAD-BEEFDEADBEEF"}"#.utf8)
      )
    )

    XCTAssertEqual(
      Session(
        flash: nil,
        user: .ghosting(
          ghosteeId: User.ID(uuidString: "00000000-dead-beef-dead-beefdeadbeef")!,
          ghosterId: User.ID(uuidString: "99999999-dead-beef-dead-beefdeadbeef")!
        )
      ),
      try JSONDecoder().decode(
        Session.self,
        from: Data(
          #"{"user":{"ghosteeId":"00000000-DEAD-BEEF-DEAD-BEEFDEADBEEF","ghosterId":"99999999-DEAD-BEEF-DEAD-BEEFDEADBEEF"}}"#
            .utf8)
      )
    )

    XCTAssertEqual(
      Session(
        flash: nil,
        issuedAt: .mock,
        user: .standard(
          User.ID(uuidString: "deadbeef-dead-beef-dead-beefdeadbeef")!)
      ),
      try JSONDecoder().decode(
        Session.self,
        from: Data(
          #"{"issuedAt":539049600,"userId":"DEADBEEF-DEAD-BEEF-DEAD-BEEFDEADBEEF"}"#.utf8
        )
      )
    )
  }

  @MainActor
  func testRefresh_LoggedIn() async throws {
    let conn = await siteMiddleware(connection(from: request(to: .home, session: .loggedIn)))

    XCTAssertEqual(
      conn.sessionCookies,
      [
        #"pf_session={"issuedAt":539049600,"userId":"00000000-0000-0000-0000-000000000000"}; "#
          + "Expires=Wed, 7 Feb 2018 00:00:00 GMT; Path=/; SameSite=Lax"
      ]
    )
  }

  @MainActor
  func testRefresh_LoggedIn_SlidesFromLastRequest() async throws {
    var session = Session.loggedIn
    session.issuedAt = Date.mock.addingTimeInterval(-6 * day)
    let conn = await siteMiddleware(connection(from: request(to: .home, session: session)))

    XCTAssertEqual(
      conn.sessionCookies,
      [
        #"pf_session={"issuedAt":539049600,"userId":"00000000-0000-0000-0000-000000000000"}; "#
          + "Expires=Wed, 7 Feb 2018 00:00:00 GMT; Path=/; SameSite=Lax"
      ]
    )
  }

  @MainActor
  func testRefresh_LoggedOut() async throws {
    let conn = await siteMiddleware(connection(from: request(to: .home, session: .loggedOut)))

    XCTAssertEqual(conn.sessionCookies, [])
  }

  @MainActor
  func testRefresh_DoesNotOverrideLogout() async throws {
    let conn = await siteMiddleware(
      connection(from: request(to: .auth(.logout), session: .loggedIn))
    )

    XCTAssertEqual(
      conn.sessionCookies,
      [
        #"pf_session={"issuedAt":539049600}; "#
          + "Expires=Wed, 7 Feb 2018 00:00:00 GMT; Path=/; SameSite=Lax"
      ]
    )
  }

  @MainActor
  func testExpiration() async throws {
    var session = Session.loggedIn

    session.issuedAt = Date.mock.addingTimeInterval(-7 * day)
    XCTAssertEqual(request(to: .home, session: session).session, session)

    session.issuedAt = Date.mock.addingTimeInterval(-7 * day - 1)
    XCTAssertEqual(request(to: .home, session: session).session, .empty)

    session.issuedAt = nil
    XCTAssertEqual(request(to: .home, session: session).session, session)
  }

  @MainActor
  func testExpiration_ExpiredSessionIsLoggedOut() async throws {
    var session = Session.loggedIn
    session.issuedAt = Date.mock.addingTimeInterval(-7 * day - 1)
    let expired = await siteMiddleware(
      connection(from: request(to: .account(), session: session))
    )
    let loggedOut = await siteMiddleware(
      connection(from: request(to: .account(), session: .loggedOut))
    )

    XCTAssertEqual(expired.response.status.rawValue, 302)
    XCTAssertEqual(expired.response.status.rawValue, loggedOut.response.status.rawValue)
    XCTAssertEqual(
      expired.response.headers.map { "\($0.name): \($0.value)" },
      loggedOut.response.headers.map { "\($0.name): \($0.value)" }
    )
    XCTAssertEqual(expired.sessionCookies.filter { $0.contains("userId") }, [])
  }
}

private let day: TimeInterval = 60 * 60 * 24

extension Conn {
  fileprivate var sessionCookies: [String] {
    self.response.headers
      .filter { $0.name == "Set-Cookie" && $0.value.hasPrefix("pf_session=") }
      .map(\.value)
  }
}
