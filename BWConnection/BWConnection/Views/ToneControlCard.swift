import SwiftUI

/// Tarjeta de agudos y graves, con una escala de marcas por control.
struct ToneControlCard: View {
    let state: DeviceState

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.toneCardSpacing) {
            ToneRow(title: "AGUDOS", value: state.treble) { await state.setTreble($0) }
            ToneRow(title: "BASS", value: state.bass) { await state.setBass($0) }
        }
        .padding(Layout.cardPadding)
        .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
        )
    }
}

/// Una fila: rótulo, escala con las marcas y el indicador, y las etiquetas de valor.
private struct ToneRow: View {
    let title: String
    let value: Int?
    let onCommit: (Int) async -> Void

    /// Borrador mientras se arrastra: manda sobre el valor del auricular.
    @State private var draft: Int?

    /// El rango es de −6 a +6 dB, en décimas de decibelio.
    private static let range: Double = 60
    /// Medio decibelio.
    private static let step: Double = 5
    private static let dotCount = 13

    private var current: Int { draft ?? value ?? 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.toneRowSpacing) {
            Text(title)
                .font(.sectionLabel)
                .tracking(Layout.sectionLabelTracking)
                .foregroundStyle(Theme.textSecondary)

            gauge

            HStack {
                label("−6dB")
                Spacer()
                label("0")
                Spacer()
                label("6dB")
            }
            .padding(.horizontal, Layout.gaugeLabelHPadding)
        }
    }

    private var gauge: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let knob = Layout.gaugeHeight
            let dotRadius = Layout.gaugeDotSize / 2
            let fraction = (Double(current) + Self.range) / (Self.range * 2)
            // El centro de cada punto va de `dotRadius` al último; el indicador se
            // coloca sobre esa misma recta, sin recortar: en los extremos sobresale
            // unos píxeles dentro del relleno lateral.
            let center = dotRadius + CGFloat(fraction) * (width - dotRadius * 2)
            let x = center - knob / 2

            ZStack(alignment: .leading) {
                HStack(spacing: 0) {
                    ForEach(0..<Self.dotCount, id: \.self) { index in
                        Circle()
                            .fill(Theme.gaugeDot)
                            .frame(width: Layout.gaugeDotSize, height: Layout.gaugeDotSize)

                        if index < Self.dotCount - 1 { Spacer(minLength: 0) }
                    }
                }
                .frame(height: knob)

                Circle()
                    .fill(Theme.accent)
                    .frame(width: knob, height: knob)
                    .shadow(color: Theme.accent.opacity(0.3), radius: 4)
                    .shadow(color: Theme.accent.opacity(0.2), radius: 8)
                    .offset(x: x)
            }
            .frame(height: knob)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let fraction = (gesture.location.x - dotRadius) / (width - dotRadius * 2)
                        let raw = Double(fraction) * Self.range * 2 - Self.range
                        draft = snap(raw)
                    }
                    .onEnded { _ in
                        guard let value = draft else { return }
                        Task {
                            await onCommit(value)
                            try? await Task.sleep(for: .milliseconds(400))
                            // Si el auricular confirmó el mismo valor, se suelta el
                            // borrador. Si devolvió otro, manda el auricular.
                            if draft == value { draft = nil }
                        }
                    }
            )
        }
        .frame(height: Layout.gaugeHeight)
        .padding(.top, Layout.gaugeTopPadding)
        .padding(.bottom, Layout.gaugeBottomPadding)
        .padding(.horizontal, Layout.gaugeHPadding)
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.gaugeLabel)
            .foregroundStyle(Theme.textSection)
    }

    /// Ajusta al medio decibelio más cercano dentro del rango.
    private func snap(_ raw: Double) -> Int {
        let snapped = (raw / Self.step).rounded() * Self.step
        return min(60, max(-60, Int(snapped)))
    }
}
