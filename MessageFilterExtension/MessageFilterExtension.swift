import IdentityLookup
import Foundation

final class MessageFilterExtension: ILMessageFilterExtension {}

extension MessageFilterExtension: ILMessageFilterQueryHandling {
    func handle(
        _ queryRequest: ILMessageFilterQueryRequest,
        context: ILMessageFilterExtensionContext,
        completion: @escaping (ILMessageFilterQueryResponse) -> Void
    ) {
        let response = ILMessageFilterQueryResponse()
        let sender = queryRequest.sender ?? ""
        let body = queryRequest.messageBody ?? ""

        let score = SpamScoringEngine.calculateScore(sender: sender, body: body)

        if score <= 0 {
            response.action = .allow
        } else if score >= 4 {
            response.action = .junk
        } else {
            response.action = .promotion
        }

        completion(response)
    }
}
