import AppKit
import SwiftUI


@MainActor
final class PetMood: ObservableObject {
    enum Mood: CaseIterable { case idle, walk, dance, nap, think }
    @Published var mood: Mood = .idle
    @Published var showChat = false
    @Published var tilt: Double = 0
    @Published var bounce: CGFloat = 0
    @Published var speech = "hi!"

    private var moodTimer: Timer?

    init() { scheduleNextMood() }

    func scheduleNextMood() {
        moodTimer?.invalidate()
        let delay = Double.random(in: 9...19)
        moodTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                let choices: [Mood] = [.idle, .dance, .nap, .think]
                self.mood = choices.randomElement() ?? .idle
                self.speech = ["✨", "...", "zzz", "boop!", "♪", "hello!"] .randomElement() ?? "hi!"
                withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
                    self.bounce = self.mood == .dance ? -12 : 0
                    self.tilt = self.mood == .dance ? Double.random(in: -13...13) : 0
                }
                self.scheduleNextMood()
            }
        }
    }



    func tap() {
        mood = .dance
        speech = showChat ? "let's go!" : "need a hand?"
        showChat.toggle()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.45)) {
            bounce = -16
            tilt = 8
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            withAnimation(.spring()) { self.bounce = 0; self.tilt = 0 }
        }
    }
}
@MainActor
final class PetDirection: ObservableObject {
    @Published var isFacingRight = true
}
struct PetView: View {
    @StateObject private var pet = PetMood()
     @ObservedObject var direction: PetDirection
    @State private var blink = false

    var body: some View {
        VStack(spacing: 2) {
            if pet.showChat {
                chatBubble
                    .transition(.scale.combined(with: .opacity))
            } else if pet.mood == .nap || pet.mood == .think || pet.mood == .dance {
                speechBubble
                    .transition(.scale.combined(with: .opacity))
            }

            Button(action: pet.tap) {
                ZStack {
                    Group {
    if let imageURL = Bundle.module.url(
        forResource: "Mochi-open",
        withExtension: "png"
    ),
    let nsImage = NSImage(contentsOf: imageURL) {

        Image(nsImage: nsImage)
            .resizable()
            .scaledToFit()
            .frame(width: 142, height: 150)
            .scaleEffect(
    x: direction.isFacingRight ? 1 : -1,
    y: 1
)

    } else {
        Text("ROBOT IMAGE NOT FOUND")
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(.red)
    }
}
.frame(width: 142, height: 150)
                        .rotationEffect(.degrees(pet.tilt))
                        .offset(y: pet.bounce)
                        .scaleEffect(pet.mood == .nap ? CGSize(width: 1.05, height: 0.88) : CGSize(width: 1, height: 1))
                        .shadow(color: .black.opacity(0.13), radius: 5, y: 4)

                    if pet.mood == .nap {
                        Text("z Z z")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.mint)
                            .offset(x: 48, y: -65)
                    }
                    if pet.mood == .dance {
                        Text("✦")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(Color.orange)
                            .offset(x: 55, y: -38)
                    }
                }
                .frame(width: 170, height: 154)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Click Mochi")

            Text("boop")
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary.opacity(0.7))
        }
        .frame(width: 190, height: 190)
        .background(Color.clear)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { blink.toggle() }
        }
        .contextMenu {
            Button("Wake up / say hello") { pet.tap() }
            Button("Dance!") { pet.mood = .dance; pet.speech = "♪" }
            Button("Take a nap") { pet.mood = .nap; pet.speech = "zzz" }
            Divider()
            Button("Quit Mochi") { NSApp.terminate(nil) }
        }
    }

    private var speechBubble: some View {
        Text(pet.speech)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(Color(red: 0.13, green: 0.22, blue: 0.24))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(.regularMaterial, in: Capsule())
            .overlay(Capsule().stroke(Color.mint.opacity(0.35), lineWidth: 1))
    }

    private var chatBubble: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("MOCHI")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .tracking(1)
                Spacer()
                Button { withAnimation { pet.showChat = false } } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }.buttonStyle(.plain)
            }
            Text("Hi! I'm Mochi, your little desktop buddy!")
                .font(.system(size: 12, weight: .medium, design: .rounded))
            Text("Next: we'll give me a private, on-demand way to look at your screen and ask ChatGPT for help.")
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(11)
        .frame(width: 178)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.mint.opacity(0.4), lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }
}
