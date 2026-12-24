import SwiftUI

struct TaskDetailQuestionSection: View {
    let questions: [TaskDetailQuestionUiModel]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            MomensSectionTitle("열린질문", style: .bold, detail: "\(questions.count)")

            VStack(spacing: 0) {
                ForEach(questions) { question in
                    MomensQuestionBox(
                        text: question.body,
                        style: question.id == questions.last?.id ? .default : .line
                    )
                }
            }
        }
    }
}

#Preview("Questions - Multiple and Empty") {
    VStack(alignment: .leading, spacing: 18) {
        TaskDetailQuestionSection(questions: [
            .init(id: "1", body: "사용자에게 비밀번호 기준을 얼마나 구체적으로 알려줘야 할까요?"),
            .init(id: "2", body: "에러 메시지 정책을 언제 확정할까요?")
        ])
        TaskDetailQuestionSection(questions: [])
    }
    .padding(20)
}
