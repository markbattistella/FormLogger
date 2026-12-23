//
// Project: FormLogger
// Author: Mark Battistella
// Website: https://markbattistella.com
//

import Foundation

extension FormManager {

    /// An issue a later submission can comment on instead of opening a new one.
    public struct AppendTarget: Codable, Hashable, Sendable {

        /// The GitHub issue number.
        public let issue: Int

        /// The proof the server issued with that issue, which only works for it.
        public let token: String

        public init(issue: Int, token: String) {
            self.issue = issue
            self.token = token
        }
    }

    /// What the server reported about a submission it accepted.
    public struct Submission: Sendable {

        /// The issue the submission created or commented on.
        public let issue: Int

        /// The issue's web address.
        public let url: URL?

        /// Whether this was a comment on an earlier issue and not a new one.
        public let wasAppended: Bool

        /// Where a later submission can append, when the server allows it.
        public let appendTarget: AppendTarget?
    }
}

/// The success reply of the form service. Every field is optional so an older
/// server, or a reply in another shape, still counts as a sent submission.
internal struct SubmissionResponse: Decodable {

    let issue: Int?
    let url: String?
    let appendToken: String?
    let appended: Bool?

    /// `nil` for the spam trap's reply, which names issue 0 and nothing real.
    var submission: FormManager.Submission? {
        guard let issue, issue > 0 else { return nil }
        let wasAppended = appended ?? false
        return FormManager.Submission(
            issue: issue,
            url: url.flatMap(URL.init(string:)),
            wasAppended: wasAppended,
            appendTarget: appendToken.map { FormManager.AppendTarget(issue: issue, token: $0) }
        )
    }
}
