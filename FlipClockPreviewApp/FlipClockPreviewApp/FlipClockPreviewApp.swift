import AppKit
import QuartzCore

@main
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let size = NSSize(width: min(max(screenFrame.width * 0.78, 960), 1440), height: min(max(screenFrame.height * 0.78, 640), 960))
        let origin = NSPoint(
            x: screenFrame.midX - size.width / 2,
            y: screenFrame.midY - size.height / 2
        )

        let window = NSWindow(
            contentRect: NSRect(origin: origin, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Flip Clock Preview"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isOpaque = true
        window.backgroundColor = NSColor(calibratedWhite: 0.04, alpha: 1.0)
        window.center()
        window.contentView = PreviewContainerView(frame: window.contentView?.bounds ?? .zero)
        window.makeKeyAndOrderFront(nil)
        window.minSize = NSSize(width: 860, height: 560)

        self.window = window
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

final class PreviewContainerView: NSView {
    private let clockView = FlipClockDisplayView()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedWhite: 0.04, alpha: 1.0).cgColor

        clockView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(clockView)

        NSLayoutConstraint.activate([
            clockView.leadingAnchor.constraint(equalTo: leadingAnchor),
            clockView.trailingAnchor.constraint(equalTo: trailingAnchor),
            clockView.topAnchor.constraint(equalTo: topAnchor),
            clockView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

final class FlipClockDisplayView: NSView {
    private let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HHmmss"
        return formatter
    }()

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "EEEE · yyyy年M月d日"
        return formatter
    }()

    private var timer: Timer?
    private var currentValue = ""
    private let stackView = NSStackView()
    private let dateLabel = NSTextField(labelWithString: "")
    private var digitViews: [FlipDigitView] = []
    private var colonLabels: [NSTextField] = []
    private var colonWidthConstraints: [NSLayoutConstraint] = []

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupView()
        refreshClock(force: true)
        startTimer()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
        refreshClock(force: true)
        startTimer()
    }

    deinit {
        timer?.invalidate()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil {
            timer?.invalidate()
            timer = nil
        } else if timer == nil {
            startTimer()
        }
    }

    override func layout() {
        super.layout()
        updateScale()
    }

    private func setupView() {
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedWhite: 0.04, alpha: 1.0).cgColor

        stackView.orientation = .horizontal
        stackView.alignment = .centerY
        stackView.distribution = .fill
        stackView.spacing = 22
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        for index in 0..<6 {
            let digitView = FlipDigitView(frame: .zero)
            digitViews.append(digitView)
            stackView.addArrangedSubview(digitView)

            if index == 1 || index == 3 {
                let colon = makeColonLabel()
                colonLabels.append(colon)
                stackView.addArrangedSubview(colon)
            }
        }

        dateLabel.font = NSFont.monospacedSystemFont(ofSize: 26, weight: .medium)
        dateLabel.textColor = NSColor(calibratedWhite: 0.86, alpha: 1.0)
        dateLabel.alignment = .center
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(dateLabel)

        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -24),
            dateLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            dateLabel.topAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 28)
        ])
    }

    private func makeColonLabel() -> NSTextField {
        let label = NSTextField(labelWithString: ":")
        label.font = NSFont.monospacedDigitSystemFont(ofSize: 112, weight: .bold)
        label.textColor = NSColor(calibratedWhite: 0.92, alpha: 0.9)
        label.alignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        let widthConstraint = label.widthAnchor.constraint(equalToConstant: 38)
        widthConstraint.isActive = true
        colonWidthConstraints.append(widthConstraint)
        return label
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            self?.refreshClock(force: false)
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    private func refreshClock(force: Bool) {
        let now = Date()
        let nextValue = formatter.string(from: now)
        dateLabel.stringValue = dateFormatter.string(from: now)

        if force || currentValue.isEmpty {
            currentValue = nextValue
            for (index, char) in nextValue.enumerated() {
                digitViews[index].setDigit(String(char), animated: false)
            }
            return
        }

        guard nextValue != currentValue else { return }

        let oldChars = Array(currentValue)
        let newChars = Array(nextValue)
        for index in 0..<min(oldChars.count, newChars.count) where oldChars[index] != newChars[index] {
            digitViews[index].setDigit(String(newChars[index]), animated: true)
        }
        currentValue = nextValue
    }

    private func updateScale() {
        let width = bounds.width
        let height = bounds.height
        let baseScale = min(width / 1500.0, height / 700.0)
        let scale = max(CGFloat(0.46), min(baseScale, 1.15))

        stackView.spacing = max(CGFloat(8), 22 * scale)

        for digitView in digitViews {
            digitView.setScale(scale)
        }

        let colonFontSize = 112 * scale
        for (index, colon) in colonLabels.enumerated() {
            colon.font = NSFont.monospacedDigitSystemFont(ofSize: colonFontSize, weight: .bold)
            colonWidthConstraints[index].constant = 38 * scale
        }

        dateLabel.font = NSFont.monospacedSystemFont(ofSize: max(15, 26 * scale), weight: .medium)
    }
}

private final class FlipDigitView: NSView {
    private let cornerRadius: CGFloat = 16
    private let topStatic = DigitHalfView(position: .top)
    private let bottomStatic = DigitHalfView(position: .bottom)
    private let topFlip = DigitHalfView(position: .top)
    private let bottomFlip = DigitHalfView(position: .bottom)
    private let separator = CALayer()
    private var digit = "0"
    private var scale: CGFloat = 1.0
    private var isAnimating = false

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.masksToBounds = false
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
        layer?.masksToBounds = false
        setup()
    }

    override var intrinsicContentSize: NSSize {
        NSSize(width: 170 * scale, height: 220 * scale)
    }

    override func layout() {
        super.layout()

        let halfHeight = bounds.height / 2
        topStatic.frame = NSRect(x: 0, y: halfHeight, width: bounds.width, height: halfHeight)
        bottomStatic.frame = NSRect(x: 0, y: 0, width: bounds.width, height: halfHeight)
        topFlip.frame = topStatic.frame
        bottomFlip.frame = bottomStatic.frame

        separator.frame = CGRect(x: 0, y: halfHeight - 1, width: bounds.width, height: 2)
        separator.backgroundColor = NSColor(calibratedWhite: 0.08, alpha: 1.0).cgColor
    }

    func setScale(_ newScale: CGFloat) {
        scale = newScale
        invalidateIntrinsicContentSize()
        needsLayout = true
    }

    func setDigit(_ newDigit: String, animated: Bool) {
        if !animated || newDigit == digit {
            digit = newDigit
            topStatic.text = newDigit
            bottomStatic.text = newDigit
            topFlip.isHidden = true
            bottomFlip.isHidden = true
            return
        }

        if isAnimating {
            topFlip.layer?.removeAllAnimations()
            bottomFlip.layer?.removeAllAnimations()
            isAnimating = false
        }

        isAnimating = true

        topStatic.text = digit
        bottomStatic.text = newDigit
        topFlip.text = digit
        bottomFlip.text = newDigit
        topFlip.isHidden = false
        bottomFlip.isHidden = false

        let perspective = CATransform3DIdentity.withPerspective(1.0 / 900.0)

        topFlip.layer?.anchorPoint = CGPoint(x: 0.5, y: 0.0)
        topFlip.layer?.position = CGPoint(x: bounds.midX, y: bounds.height / 2)
        topFlip.layer?.zPosition = 3
        topFlip.layer?.transform = perspective

        bottomFlip.layer?.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        bottomFlip.layer?.position = CGPoint(x: bounds.midX, y: bounds.height / 2)
        bottomFlip.layer?.zPosition = 2
        bottomFlip.layer?.transform = CATransform3DRotate(perspective, .pi / 2, 1, 0, 0)

        animateLayer(
            topFlip.layer,
            to: CATransform3DRotate(perspective, -.pi / 2, 1, 0, 0),
            duration: 0.24,
            timing: .easeIn
        ) { [weak self] in
            guard let self else { return }

            self.topStatic.text = newDigit

            self.animateLayer(
                self.bottomFlip.layer,
                to: perspective,
                duration: 0.24,
                timing: .easeOut
            ) { [weak self] in
                guard let self else { return }
                self.digit = newDigit
                self.topStatic.text = newDigit
                self.bottomStatic.text = newDigit
                self.topFlip.isHidden = true
                self.bottomFlip.isHidden = true
                self.isAnimating = false
            }
        }
    }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false
        wantsLayer = true
        layer?.cornerRadius = cornerRadius
        layer?.shadowColor = NSColor.black.cgColor
        layer?.shadowOpacity = 0.35
        layer?.shadowRadius = 16
        layer?.shadowOffset = CGSize(width: 0, height: -6)

        [topStatic, bottomStatic, topFlip, bottomFlip].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = true
            $0.wantsLayer = true
            addSubview($0)
        }

        topFlip.isHidden = true
        bottomFlip.isHidden = true

        separator.cornerRadius = 1
        layer?.addSublayer(separator)

        topStatic.text = digit
        bottomStatic.text = digit
    }

    private func animateLayer(
        _ layer: CALayer?,
        to transform: CATransform3D,
        duration: CFTimeInterval,
        timing: CAMediaTimingFunctionName,
        completion: @escaping () -> Void
    ) {
        guard let layer else {
            completion()
            return
        }

        CATransaction.begin()
        CATransaction.setAnimationDuration(duration)
        CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: timing))
        CATransaction.setCompletionBlock(completion)
        layer.transform = transform
        CATransaction.commit()
    }
}

private final class DigitHalfView: NSView {
    enum Position {
        case top
        case bottom
    }

    var text: String = "0" {
        didSet { needsDisplay = true }
    }

    private let position: Position

    init(position: Position) {
        self.position = position
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        self.position = .top
        super.init(coder: coder)
    }

    override func draw(_ dirtyRect: NSRect) {
        let rect = bounds
        let path = NSBezierPath(roundedRect: rect, xRadius: 16, yRadius: 16)
        (position == .top ? NSColor(calibratedWhite: 0.14, alpha: 1.0) : NSColor(calibratedWhite: 0.11, alpha: 1.0)).setFill()
        path.fill()

        NSColor(calibratedWhite: 0.22, alpha: 1.0).setStroke()
        path.lineWidth = 1
        path.stroke()

        let font = NSFont.monospacedDigitSystemFont(ofSize: rect.height * 1.25, weight: .heavy)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor(calibratedWhite: 0.96, alpha: 1.0)
        ]

        let textSize = text.size(withAttributes: attrs)
        let fullHeight = rect.height * 2
        let baseY = position == .top
            ? rect.height - (fullHeight - textSize.height) / 2 - textSize.height * 0.07
            : -(fullHeight - textSize.height) / 2 - textSize.height * 0.07
        let textRect = NSRect(
            x: (rect.width - textSize.width) / 2,
            y: baseY,
            width: textSize.width,
            height: textSize.height
        )
        text.draw(in: textRect, withAttributes: attrs)

        let gloss = NSGradient(colors: [
            NSColor.white.withAlphaComponent(position == .top ? 0.08 : 0.03),
            NSColor.clear
        ])
        gloss?.draw(in: rect, angle: 90)
    }
}

private extension CATransform3D {
    func withPerspective(_ m34: CGFloat) -> CATransform3D {
        var transform = self
        transform.m34 = -m34
        return transform
    }
}
