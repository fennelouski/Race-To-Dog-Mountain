import SwiftUI

struct MountainRules: View {
    var onPlay: () -> Void
    @State private var lesson: MountainTutorial

    init(initialStep: Int = 0, onPlay: @escaping () -> Void) {
        self.onPlay = onPlay
        var lesson = MountainTutorial()
#if os(tvOS)
        for _ in 0..<min(max(0, initialStep), MountainTutorial.lastStep) { _ = lesson.advancePage() }
#elseif DEBUG
        // Marketing capture can open the guide partway through.
        for _ in 0..<(MountainShowcase.scene?.tutorialSteps ?? 0) { lesson.choose(lesson.game.legalMoves[lesson.game.legalMoves.count / 2]) }
#endif
        _lesson = State(initialValue: lesson)
    }
    @State private var feedback: [MountainMoveFeedback] = []
    @State private var moveChange: MountainTutorial.StepChange?
    @State private var motionEvent = 0
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled", store: MountainExperience.defaults) private var animationsEnabled = true
    @Environment(\.layoutDirection) private var layoutDirection
#if os(tvOS)
    @FocusState private var nextControlFocused: Bool
#endif

    private var title: String {
        if lesson.finished { return String(localized: "Ready to tangle") }
        return lesson.game.turn == 0
            ? String(localized: "Row \(lesson.game.row + 1) highlighted")
            : String(localized: "Column \(lesson.game.column + 1) highlighted")
    }
    private var detail: String {
        if lesson.finished { return String(localized: "When the next player has no moves, the higher score wins.") }
        return lesson.game.turn == 0 ? String(localized: "Sets the next player's column")
                                    : String(localized: "Sets the next player's row")
    }
    var body: some View {
#if os(tvOS)
        GeometryReader { geometry in
            HStack(spacing: 64) {
                VStack(alignment: .leading, spacing: 24) {
                    Text(title).id(title).transition(textTransition)
                        .font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("tutorial-heading")
                    Text(detail).id(detail).transition(textTransition).font(.body)
                    stepControls
                }
                .frame(maxWidth: 640, alignment: .leading)
                VStack(spacing: 18) {
                    HStack(spacing: 16) { score(0); score(1) }
                    tutorialBoard(side: min(geometry.size.height * 0.68, geometry.size.width * 0.37))
                }
                .frame(maxWidth: 640)
            }
            .padding(48)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .defaultFocus($nextControlFocused, true)
            .overlayPreferenceValue(MountainMoveAnchors.self) { anchors in
                MountainMoveEffects(events: $feedback, anchors: anchors, reduceMotion: reduceMotion || !animationsEnabled)
            }
        }
        .foregroundStyle(MountainStyle.cream).tint(MountainStyle.gold)
#else
        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 16) {
                        MountainReservedText(lines: typeSize.isAccessibilitySize ? 4 : 2) {
                            Text(title).id(title).transition(textTransition)
                        }
                        .font(.title2.bold()).multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader).accessibilityIdentifier("tutorial-heading")
                        HStack(spacing: 16) { score(0); score(1) }
                        // Keep this very same grid mounted for every step. Each
                        // slot keeps its original ID while game state paints it.
                        tutorialBoard(side: boardSide(geometry.size))
                        MountainReservedText(lines: typeSize.isAccessibilitySize ? 9 : 4) {
                            Text(detail).id(detail).transition(textTransition)
                        }
                        .font(.body).multilineTextAlignment(.center)
                        stepControls
#if os(iOS)
                        if !lesson.finished {
                            Image(systemName: "hand.draw")
                                .font(.footnote).foregroundStyle(MountainStyle.cream.opacity(0.72))
                                .accessibilityHidden(true)
                        }
#endif
                        Button(action: onPlay) { Text("Play").frame(maxWidth: .infinity) }
                            .buttonStyle(MountainButton(prominent: true))
                            .opacity(lesson.finished ? 1 : 0).disabled(!lesson.finished).accessibilityHidden(!lesson.finished)
                            .accessibilityIdentifier("tutorial-finish")
                    }.padding(16).frame(maxWidth: guideWidth).frame(maxWidth: .infinity)
                }.scrollIndicators(.hidden)
#if os(iOS)
                    // Observe horizontal drags on the whole guide without taking over tile taps or vertical scrolling.
                    .simultaneousGesture(pageSwipe)
#endif
                    .overlayPreferenceValue(MountainMoveAnchors.self) { anchors in
                        MountainMoveEffects(events: $feedback, anchors: anchors, reduceMotion: reduceMotion || !animationsEnabled)
                    }
            }.background(MountainStyle.ink).navigationTitle("How to play").mountainInlineTitle()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Image(systemName: "xmark").frame(minWidth: 44, minHeight: 44) }
                            .accessibilityLabel("Close guide").accessibilityIdentifier("close-tutorial")
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if !lesson.finished {
                            Button(action: onPlay) { Label("Play", systemImage: "play.fill").frame(minHeight: 44) }
                                .accessibilityIdentifier("tutorial-play")
                        }
                    }
                }
        }.foregroundStyle(MountainStyle.cream).tint(MountainStyle.gold).preferredColorScheme(.dark)
#endif
    }
    private func tutorialBoard(side: CGFloat) -> some View {
        MountainBoard(game: lesson.game, availableWidth: side, fitAllSizes: true,
                      interactive: !lesson.finished && !lesson.game.isOver, lastMove: lesson.lastMove,
                      lastPoints: lesson.lastPoints, selected: restoredTile) { choose($0) }
            .accessibilityIdentifier("tutorial-board")
    }
    private var pageAnimation: Animation? { reduceMotion || !animationsEnabled ? nil : .easeInOut(duration: 0.28) }
    private var textTransition: AnyTransition { pageAnimation == nil ? .identity : .opacity }
    private var restoredTile: Int? { moveChange?.forward == false ? moveChange?.tile : nil }
    private var guideWidth: CGFloat { 520 }
    private var stepControls: some View {
#if os(tvOS)
        VStack(alignment: .leading, spacing: 18) {
            Text("Step \(lesson.step + 1) of \(MountainTutorial.lastStep + 1)")
                .accessibilityIdentifier("tutorial-progress")
            HStack(spacing: 16) {
                Button { navigate(lesson.step - 1) } label: {
                    Label("Previous step", systemImage: "chevron.left")
                }.disabled(lesson.step == 0).accessibilityIdentifier("tutorial-back")
                Button {
                    if lesson.finished || (lesson.game.isOver && !lesson.canGoForward) { onPlay() }
                    else { nextPage() }
                } label: {
                    if lesson.finished || (lesson.game.isOver && !lesson.canGoForward) {
                        Label("Done", systemImage: "checkmark")
                    } else {
                        Label("Next", systemImage: "chevron.right")
                    }
                }
                .accessibilityIdentifier("tutorial-next")
                .focused($nextControlFocused)
            }
            Button(action: onPlay) { Label("Close guide", systemImage: "xmark") }
                .accessibilityIdentifier("close-tutorial")
        }.focusSection()
#else
        HStack(spacing: 16) {
            Button { navigate(lesson.step - 1) } label: {
                Image(systemName: "chevron.left").frame(width: 44, height: 44)
            }
            .disabled(lesson.step == 0).accessibilityLabel("Previous step").accessibilityIdentifier("tutorial-back")
            HStack(spacing: 8) {
                ForEach(0...MountainTutorial.lastStep, id: \.self) { page in
                    Circle().fill(page == lesson.step ? MountainStyle.gold : MountainStyle.cream.opacity(0.25))
                        .frame(width: 7, height: 7)
                }
            }.frame(maxWidth: .infinity).accessibilityElement(children: .ignore)
                .accessibilityLabel("Step \(lesson.step + 1) of \(MountainTutorial.lastStep + 1)")
            Button(action: nextPage) {
                Image(systemName: "chevron.right").frame(width: 44, height: 44)
            }
            .disabled(lesson.finished || (lesson.game.isOver && !lesson.canGoForward))
            .accessibilityLabel(Text("Step \(min(lesson.step + 2, MountainTutorial.lastStep + 1)) of \(MountainTutorial.lastStep + 1)"))
            .accessibilityIdentifier("tutorial-next")
        }
#endif
    }
#if os(iOS)
    private var pageSwipe: some Gesture {
        DragGesture(minimumDistance: 35).onEnded { value in
            guard abs(value.translation.width) >= 44,
                  abs(value.translation.width) > abs(value.translation.height) * 1.35 else { return }
            let isForward = layoutDirection == .rightToLeft ? value.translation.width > 0 : value.translation.width < 0
            if isForward { nextPage() }
            else if lesson.step > 0 { navigate(lesson.step - 1) }
        }
    }
#endif
    private func nextPage() { update { $0.advancePage() } }
    private func boardSide(_ size: CGSize) -> CGFloat { min(max(176, size.height * 0.44), min(400, size.width - 32)) }
    private func navigate(_ step: Int) {
        update {
            let before = $0.step
            $0.navigate(to: step)
            return $0.step != before
        }
    }
    private func choose(_ tile: Int) { update { $0.choose(tile) } }
    private func update(_ action: (inout MountainTutorial) -> Bool) {
        let previousStep = lesson.step
        var next = lesson
        guard action(&next), let change = next.change(from: previousStep) else { return }
        motionEvent += 1
        // Animates actual active-lane tint, last picked ring, real score and
        // the removed/restored slot together, not a screenshot or replacement.
        withAnimation(pageAnimation) {
            moveChange = change
            lesson = next
        }
        // Only a real forward move flies points to its scorer. Back restores
        // the tile and score in place and never emits a misleading new gain.
        if pageAnimation != nil && change.forward {
            feedback = MountainMoveFeedback(id: motionEvent, tile: change.tile, player: change.player,
                                            points: change.points, maximum: 16).adding(to: [])
        } else {
            feedback.removeAll()
        }
    }
    private func score(_ player: Int) -> some View {
        HStack(spacing: 12) {
            Text(player == 0 ? String(localized: "You") : String(localized: "Friend")).font(.subheadline.bold())
            Spacer(minLength: 4)
            MountainReservedText { MountainScoreNumber(value: Double(lesson.game.scores[player])) }
                .font(.title2.bold()).frame(width: 48)
                .anchorPreference(key: MountainMoveAnchors.self, value: .bounds) { [.score(player): $0] }
        }.padding(12).foregroundStyle(MountainStyle.player(player))
            .background(MountainStyle.player(player).opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
            .overlay { MountainPlayerHighlight(player: player, active: lesson.game.turn == player && !lesson.finished) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(player == 0 ? String(localized: "You, \(lesson.game.scores[player]) points. Row player.") : String(localized: "Friend, \(lesson.game.scores[player]) points. Column player."))
    }
}
