import Dependencies
import Foundation
import GitHub
import HttpPipeline
import Models
import Prelude
import Tuple

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

public enum CookieTransform: String, Codable {
  case plaintext
  case encrypted
}

extension CookieTransform: DependencyKey {
  public static let liveValue = Self.encrypted
  public static let testValue = Self.plaintext
}

extension DependencyValues {
  public var cookieTransform: CookieTransform {
    get { self[CookieTransform.self] }
    set { self[CookieTransform.self] = newValue }
  }
}

/// How long a session lasts without activity.
///
/// Each request from a logged-in user re-issues the session cookie (see
/// ``Conn/refreshingSessionCookie()``), so the session only ends after this much time passes
/// without a request. The browser enforces it through the cookie's expiration, and the server
/// enforces it through ``Session/issuedAt``.
private let sessionLifetime: TimeInterval = 60 * 60 * 24 * 7

extension Conn where Step == HeadersOpen {
  public func writeSessionCookie(_ update: @escaping (inout Session) -> Void) -> Self {
    var session = self.request.session
    update(&session)
    guard session != self.request.session else { return self }
    guard let header = sessionCookieHeader(session) else { return self }

    return self.writeHeader(header)
  }

  public func flash(_ priority: Flash.Priority, _ message: String) -> Self {
    self.writeSessionCookie { $0.flash = Flash(priority, message) }
  }
}

public func writeSessionCookieMiddleware<A>(_ update: @escaping (inout Session) -> Void)
  -> (Conn<HeadersOpen, A>)
  -> IO<Conn<HeadersOpen, A>>
{

  return { conn in pure(conn.writeSessionCookie(update)) }
}

public func flash<A>(_ priority: Flash.Priority, _ message: String) -> Middleware<
  HeadersOpen, HeadersOpen, A, A
> {
  return writeSessionCookieMiddleware { $0.flash = Flash(priority, message) }
}

extension Conn where Step == ResponseEnded {
  /// Re-issues a logged-in user's session cookie so that the session's lifetime is measured from
  /// their most recent request.
  ///
  /// Does nothing if the response already sets the session cookie (logging in or out, ghosting,
  /// flash messages), since that cookie is already fresh and must not be overwritten with the
  /// request's session.
  func refreshingSessionCookie() -> Self {
    let session = self.request.session
    guard
      session.user != nil,
      !self.response.headers.contains(where: {
        $0.name == "Set-Cookie" && $0.value.hasPrefix("\(pointFreeUserSessionCookieName)=")
      }),
      let header = sessionCookieHeader(session)
    else { return self }

    var conn = self
    conn.response.headers.append(header)
    return conn
  }
}

extension URLRequest {
  /// The session stored in the request's cookie, or an empty session if there is no cookie, it
  /// can't be verified, or it was issued longer ago than the session lifetime.
  var session: Session {
    @Dependency(\.envVars.sessionSecret) var sessionSecret
    @Dependency(\.cookieTransform) var cookieTransform
    @Dependency(\.date.now) var now

    let session: Session? = self.cookies[pointFreeUserSessionCookieName]
      .flatMap { value in
        switch cookieTransform {
        case .plaintext:
          return try? JSONDecoder().decode(Session.self, from: Data(value.utf8))
        case .encrypted:
          return Response.Header
            .verifiedValue(signedCookieValue: value, secret: sessionSecret)
        }
      }
    guard let session, !session.isExpired(now: now)
    else { return .empty }
    return session
  }
}

public struct Session: Equatable {
  public var flash: Flash?
  public var gitHubAccessToken: GitHubAccessToken?
  public var gitHubAuthState: GitHubAuthState?
  /// When the cookie holding this session was written. Stamped by the server each time the cookie
  /// is issued, and `nil` only for cookies issued before this field existed.
  public var issuedAt: Date?
  public var user: User?

  public struct GitHubAuthState: Codable, Equatable {
    public var createdAt: Date
    public var value: UUID

    public static let lifetime: TimeInterval = 60 * 10

    public func isValid(_ state: UUID, now: Date) -> Bool {
      value == state && now.timeIntervalSince(createdAt) < Self.lifetime
    }
  }

  public static let empty = Session()

  /// Whether the session was issued longer ago than the session lifetime.
  ///
  /// Sessions with no `issuedAt` come from cookies issued before the field existed. They are
  /// accepted so that existing users stay logged in, and they are stamped on their next request.
  public func isExpired(now: Date) -> Bool {
    guard let issuedAt else { return false }
    return now.timeIntervalSince(issuedAt) > sessionLifetime
  }

  public var userId: Models.User.ID? {
    switch self.user {
    case let .some(.ghosting(ghosteeId, _)):
      return ghosteeId
    case let .some(.standard(userId)):
      return userId
    case .none:
      return nil
    }
  }

  public var ghosterId: Models.User.ID? {
    switch self.user {
    case let .some(.ghosting(ghosteeId: _, ghosterId: ghosterId)):
      return ghosterId
    case .some(.standard), .none:
      return nil
    }
  }

  public var ghosteeId: Models.User.ID? {
    switch self.user {
    case let .some(.ghosting(ghosteeId: ghosteeId, ghosterId: _)):
      return ghosteeId
    case .some(.standard), .none:
      return nil
    }
  }

  public enum User: Codable, Equatable {
    case ghosting(ghosteeId: Models.User.ID, ghosterId: Models.User.ID)
    case standard(Models.User.ID)

    private enum CodingKeys: CodingKey {
      case ghosteeId
      case ghosterId
      case userId
    }

    public func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)

      switch self {
      case let .ghosting(ghosteeId, ghosterId):
        try container.encode(ghosteeId, forKey: .ghosteeId)
        try container.encode(ghosterId, forKey: .ghosterId)

      case let .standard(userId):
        try container.encode(userId, forKey: .userId)
      }
    }

    public init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      do {
        self = .standard(try container.decode(Models.User.ID.self, forKey: .userId))
      } catch {
        self = .ghosting(
          ghosteeId: try container.decode(Models.User.ID.self, forKey: .ghosteeId),
          ghosterId: try container.decode(Models.User.ID.self, forKey: .ghosterId)
        )
      }
    }
  }
}

extension Session: Codable {
  private enum CodingKeys: CodingKey {
    case flash
    case gitHubAccessToken
    case gitHubAuthState
    case issuedAt
    case user
    case userId
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encodeIfPresent(self.flash, forKey: .flash)
    try container.encodeIfPresent(gitHubAccessToken, forKey: .gitHubAccessToken)
    try container.encodeIfPresent(gitHubAuthState, forKey: .gitHubAuthState)
    try container.encodeIfPresent(issuedAt, forKey: .issuedAt)
    switch self.user {
    case let .some(.standard(userId)):
      try container.encode(userId, forKey: .userId)
    case .some(.ghosting):
      try container.encodeIfPresent(self.user, forKey: .user)
    case .none:
      break
    }
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)

    self.flash = try container.decodeIfPresent(Flash.self, forKey: .flash)
    self.gitHubAccessToken = try container.decodeIfPresent(
      GitHubAccessToken.self,
      forKey: .gitHubAccessToken
    )
    self.gitHubAuthState = try container.decodeIfPresent(
      GitHubAuthState.self,
      forKey: .gitHubAuthState
    )
    self.issuedAt = try container.decodeIfPresent(Date.self, forKey: .issuedAt)
    self.user =
      (try? container.decode(Models.User.ID.self, forKey: .userId)).map(User.standard)
      ?? (try? container.decode(Session.User.self, forKey: .user))
      ?? .empty
  }
}

extension Session {
  public init(flash: Flash?, userId: Models.User.ID?) {
    self.flash = flash
    self.user = userId.map(Session.User.standard)
  }
}

private let pointFreeUserSessionCookieName = "pf_session"

/// The `Set-Cookie` header that stores the session, stamped as issued now and expiring one session
/// lifetime from now.
private func sessionCookieHeader(_ session: Session) -> Response.Header? {
  @Dependency(\.date.now) var now

  var session = session
  session.issuedAt = now
  return setCookie(
    key: pointFreeUserSessionCookieName,
    value: session,
    options: [
      .expires(now.addingTimeInterval(sessionLifetime)),
      .path("/"),
      .sameSite(.lax),
    ]
  )
}

private func setCookie<A: Encodable>(
  key: String, value: A, options: Set<Response.Header.CookieOption> = []
) -> Response.Header? {
  @Dependency(\.envVars.sessionSecret) var sessionSecret
  @Dependency(\.cookieTransform) var cookieTransform

  switch cookieTransform {
  case .plaintext:
    return (try? cookieJsonEncoder.encode(value))
      .map { String(decoding: $0, as: UTF8.self) }
      .map { Response.Header.setCookie(key, $0, options) }

  case .encrypted:
    return Response.Header
      .setSignedCookie(
        key: key,
        value: value,
        options: options,
        secret: sessionSecret,
        encrypt: true
      )
  }
}

public let cookieJsonEncoder: JSONEncoder = { () in
  let encoder = JSONEncoder()
  encoder.outputFormatting = [.sortedKeys]
  return encoder
}()
