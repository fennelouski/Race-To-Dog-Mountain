import SwiftUI

#if os(tvOS)
struct MountainRules: View {
    var onPlay: () -> Void
    @State private var lesson: MountainTutorial

    init(initialStep: Int = 0, onPlay: @escaping () -> Void) {
        self.onPlay = onPlay
        var lesson = MountainTutorial()
        for _ in 0..<min(max(0, initialStep), MountainTutorial.lastStep) { _ = lesson.advancePage() }
        _lesson = State(initialValue: lesson)
    }
    @State private var feedback: [MountainMoveFeedback] = []
    @State private var moveChange: MountainTutorial.StepChange?
    @State private var motionEvent = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled", store: MountainExperience.defaults) private var animationsEnabled = true
    @FocusState private var nextControlFocused: Bool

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
            .task {
                // The parent's Home focus leaves with the previous page. Set
                // the guide's focus after the new focus tree is mounted.
                await Task.yield()
                nextControlFocused = true
            }
            .overlayPreferenceValue(MountainMoveAnchors.self) { anchors in
                MountainMoveEffects(events: $feedback, anchors: anchors, reduceMotion: reduceMotion || !animationsEnabled)
            }
        }
        .foregroundStyle(MountainStyle.cream).tint(MountainStyle.gold)

    }
    private func tutorialBoard(side: CGFloat) -> some View {
        MountainBoard(game: lesson.game, availableWidth: side, fitAllSizes: true, numberScale: 2,
                      interactive: !lesson.finished && !lesson.game.isOver, lastMove: lesson.lastMove,
                      lastPoints: lesson.lastPoints, selected: restoredTile) { choose($0) }
            .accessibilityIdentifier("tutorial-board")
    }
    private var pageAnimation: Animation? { reduceMotion || !animationsEnabled ? nil : .easeInOut(duration: 0.28) }
    private var textTransition: AnyTransition { pageAnimation == nil ? .identity : .opacity }
    private var restoredTile: Int? { moveChange?.forward == false ? moveChange?.tile : nil }
    private var stepControls: some View {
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

    }
    private func nextPage() { update { $0.advancePage() } }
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

#else
struct MountainRules: View {
    var onPlay: () -> Void
    @State private var lesson: MountainTutorial = {
        var lesson = MountainTutorial()
#if DEBUG
        // Marketing capture can open the guide partway through.
        for _ in 0..<(MountainShowcase.scene?.tutorialSteps ?? 0) { lesson.choose(lesson.game.legalMoves[lesson.game.legalMoves.count / 2]) }
#endif
        return lesson
    }()
    @State private var feedback: [MountainMoveFeedback] = []
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("animationsEnabled", store: MountainExperience.defaults) private var animationsEnabled = true
#if os(iOS)
    @Environment(\.layoutDirection) private var layoutDirection
    private var titles: [String] {
        let row = String(localized: "Row \(lesson.game.row + 1) highlighted")
        let column = String(localized: "Column \(lesson.game.column + 1) highlighted")
        return [row, column, row, column, String(localized: "Ready to tangle")]
    }
    private let details = [
        String(localized: "Sets the next player's column"),
        String(localized: "Sets the next player's row"),
        String(localized: "Sets the next player's column"),
        String(localized: "Sets the next player's row"),
        String(localized: "When the next player has no moves, the higher score wins.")
    ]
#else
    private let titles = [String(localized: "Follow the gold row"), String(localized: "Now try the mint column"), String(localized: "Think one move ahead"), String(localized: "Leave a good path"), String(localized: "Ready to tangle")]
    private let details = [String(localized: "Tap a gold number. It adds to your score."), String(localized: "Your choice set this column. Tap a mint number."), String(localized: "Pick a gold number. Notice which column you leave."), String(localized: "Take a mint number. Used tiles stay empty."), String(localized: "When the next player has no moves, the higher score wins.")]
#endif
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 16) {
                        legacySwipeRegion(
                            MountainReservedText(lines: typeSize.isAccessibilitySize ? 4 : 2) { Text(titles[lesson.step]).id(lesson.step).transition(pageTransition) }
                            .font(.title2.bold()).multilineTextAlignment(.center)
                            .accessibilityAddTraits(.isHeader).accessibilityIdentifier("tutorial-heading")
                            .animation(pageAnimation, value: lesson.step)
                        )
                        HStack(spacing: 16) { score(0); score(1) }
                        MountainBoard(game: lesson.game, availableWidth: boardSide(geometry.size), fitAllSizes: true,
                                      interactive: !lesson.finished, lastMove: lesson.lastMove,
                                      lastPoints: lesson.lastPoints) { choose($0) }
                            .accessibilityIdentifier("tutorial-board")
                        legacySwipeRegion(
                            MountainReservedText(lines: typeSize.isAccessibilitySize ? 9 : detailLines) { Text(details[lesson.step]).id(lesson.step).transition(pageTransition) }
                            .font(.body).multilineTextAlignment(.center)
                            .animation(pageAnimation, value: lesson.step)
                        )
                        HStack(spacing: 16) {
                            Button { navigate(lesson.step - 1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                                .disabled(lesson.step == 0).accessibilityLabel("Previous step").accessibilityIdentifier("tutorial-back")
                            HStack(spacing: 8) {
                                ForEach(0...MountainTutorial.lastStep, id: \.self) { page in
                                    Circle().fill(page == lesson.step ? MountainStyle.gold : MountainStyle.cream.opacity(0.25)).frame(width: 7, height: 7)
                                }
                            }.frame(maxWidth: .infinity).accessibilityElement(children: .ignore)
                                .accessibilityLabel("Step \(lesson.step + 1) of \(MountainTutorial.lastStep + 1)")
                            Button(action: nextPage) { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                                .disabled(!nextPageEnabled).accessibilityLabel(nextPageLabel).accessibilityIdentifier("tutorial-next")
                        }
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
                    }.padding(16).frame(maxWidth: 520).frame(maxWidth: .infinity)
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
    }
    private var pageAnimation: Animation? { reduceMotion || !animationsEnabled ? nil : .easeInOut(duration: 0.25) }
    private var pageTransition: AnyTransition { reduceMotion || !animationsEnabled ? .identity : .asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity)) }
    private var pageSwipe: some Gesture {
        DragGesture(minimumDistance: 35).onEnded { value in
            guard abs(value.translation.width) > abs(value.translation.height) else { return }
#if os(iOS)
            guard abs(value.translation.width) >= 44,
                  abs(value.translation.width) > abs(value.translation.height) * 1.35 else { return }
            let isForward = layoutDirection == .rightToLeft ? value.translation.width > 0 : value.translation.width < 0
            if isForward { nextPage() }
            else if lesson.step > 0 { navigate(lesson.step - 1) }
#else
            navigate(lesson.step + (value.translation.width < 0 ? 1 : -1))
#endif
        }
    }
    @ViewBuilder private func legacySwipeRegion<Content: View>(_ content: Content) -> some View {
#if os(iOS)
        content
#else
        content.contentShape(Rectangle()).gesture(pageSwipe)
#endif
    }
    private var detailLines: Int {
#if os(iOS)
        5
#else
        3
#endif
    }
    private var nextPageEnabled: Bool {
#if os(iOS)
        !lesson.finished
#else
        lesson.canGoForward
#endif
    }
    private var nextPageLabel: Text {
#if os(iOS)
        Text("Step \(min(lesson.step + 2, MountainTutorial.lastStep + 1)) of \(MountainTutorial.lastStep + 1)")
#else
        Text("Next completed step")
#endif
    }
    private func nextPage() {
#if os(iOS)
        feedback.removeAll()
        lesson.advancePage()
#else
        navigate(lesson.step + 1)
#endif
    }
    private func boardSide(_ size: CGSize) -> CGFloat { min(max(176, size.height * 0.44), min(400, size.width - 32)) }
    private func navigate(_ step: Int) { feedback.removeAll(); lesson.navigate(to: step) }
    private func choose(_ tile: Int) {
        let before = lesson.game
        guard lesson.choose(tile) else { return }
        if !reduceMotion && animationsEnabled {
            feedback = MountainMoveFeedback(id: lesson.step, tile: tile, player: before.turn,
                                            points: before.tiles[tile].value, maximum: 16).adding(to: feedback)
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

#endif
