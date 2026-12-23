//
// Project: FormLogger
// Author: Mark Battistella
// Website: https://markbattistella.com
//

import Foundation
import Testing

@testable import FormLogger

@Suite("SubmissionResponse")
struct SubmissionResponseTests {
    private func decode(_ json: String) throws -> FormManager.Submission? {
        try JSONDecoder().decode(SubmissionResponse.self, from: Data(json.utf8)).submission
    }

    @Test("A created issue carries the target a later submission can append to")
    func createdIssueCarriesTarget() throws {
        let submission = try #require(
            try decode(
                """
                {"status":"success","issue":42,"url":"https://github.com/o/r/issues/42","appendToken":"ab12"}
                """
            )
        )

        #expect(submission.issue == 42)
        #expect(!submission.wasAppended)
        #expect(submission.appendTarget == .init(issue: 42, token: "ab12"))
    }

    @Test("An append reports that it was one")
    func appendIsReported() throws {
        let submission = try #require(
            try decode(
                """
                {"status":"success","issue":42,"appended":true}
                """
            )
        )

        #expect(submission.wasAppended)
        #expect(submission.appendTarget == nil)
    }

    @Test("A reply from a server with no token still names the issue")
    func olderServerHasNoTarget() throws {
        let submission = try #require(try decode(#"{"status":"success","issue":7}"#))

        #expect(submission.issue == 7)
        #expect(submission.appendTarget == nil)
    }

    @Test("The spam trap's issue 0 is not a submission")
    func spamTrapIsIgnored() throws {
        #expect(try decode(#"{"status":"success","issue":0}"#) == nil)
    }

    @Test("A reply in another shape is not a submission and does not throw")
    func otherShapeIsIgnored() throws {
        #expect(try decode("{}") == nil)
    }
}
