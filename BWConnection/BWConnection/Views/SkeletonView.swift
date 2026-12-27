import SwiftUI

/// Bloque de carga: ocupa el sitio de un dato antes de que llegue.
struct SkeletonBlock: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var width: CGFloat?
    var height: CGFloat = 12
    var cornerRadius: CGFloat = 6

    @State private var dimmed = false

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Theme.skeleton)
            .frame(width: width, height: height)
            .opacity(dimmed ? 0.5 : 1)
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 0.9).repeatForever(autoreverses: true),
                value: dimmed
            )
            .onAppear { dimmed = true }
    }
}

/// Tarjeta en carga, con el mismo borde y radio que las reales.
struct SkeletonCard<Content: View>: View {
    private let content: Content
    /// Alto de la tarjeta real que imita. `nil` deja que lo ponga el contenido.
    private let height: CGFloat?

    init(height: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.height = height
        self.content = content()
    }

    var body: some View {
        content
            .padding(Layout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: height, alignment: .topLeading)
            .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.cardRadius))
            .overlay(
                RoundedRectangle(cornerRadius: Layout.cardRadius)
                    .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
            )
    }
}

/// Esqueleto del panel del auricular: cada tarjeta repite la forma de la real.
struct DeviceSkeletonView: View {
    var body: some View {
        HStack(alignment: .top, spacing: Layout.cardGap) {
            VStack(spacing: Layout.cardGap) {
                deviceCard
                ambientCard
                toneCard
            }
            .frame(maxWidth: .infinity, alignment: .top)

            VStack(spacing: Layout.cardGap) {
                pairedCard
                quickActionCard
                sensorsCard
                actionsCard
            }
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .padding(Layout.contentPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .accessibilityElement()
        .accessibilityLabel("Cargando los datos del auricular")
    }

    // MARK: - Columna izquierda

    /// Ilustración grande, rótulo de transmisión y nombre.
    private var deviceCard: some View {
        SkeletonCard(height: 295) {
            VStack(alignment: .leading, spacing: 20) {
                SkeletonBlock(width: 128, height: 22, cornerRadius: 11)
                SkeletonBlock(height: 146, cornerRadius: 12)
                    .padding(.horizontal, 40)
                VStack(spacing: 8) {
                    SkeletonBlock(width: 180, height: 10)
                    SkeletonBlock(width: 140, height: 14)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    /// Título, tres círculos de modo y una frase de ayuda.
    private var ambientCard: some View {
        SkeletonCard(height: 193) {
            VStack(alignment: .leading, spacing: 20) {
                titleLine
                HStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { _ in
                        VStack(spacing: 10) {
                            SkeletonBlock(width: 56, height: 56, cornerRadius: 28)
                            SkeletonBlock(width: 58, height: 11)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                SkeletonBlock(width: 260, height: 12)
            }
        }
    }

    /// Título y dos controles con marcas.
    private var toneCard: some View {
        SkeletonCard(height: 204) {
            VStack(alignment: .leading, spacing: 22) {
                titleLine
                sliderRow
                sliderRow
            }
        }
    }

    // MARK: - Columna derecha

    /// Dos etiquetas con los equipos emparejados.
    private var pairedCard: some View {
        SkeletonCard(height: 106) {
            VStack(alignment: .leading, spacing: 14) {
                titleLine
                HStack(spacing: 10) {
                    SkeletonBlock(height: 34, cornerRadius: 17)
                    SkeletonBlock(width: 130, height: 34, cornerRadius: 17)
                }
            }
        }
    }

    /// Frase explicativa y selector.
    private var quickActionCard: some View {
        SkeletonCard(height: 175) {
            VStack(alignment: .leading, spacing: 16) {
                titleLine
                SkeletonBlock(height: 11)
                SkeletonBlock(width: 210, height: 11)
                SkeletonBlock(height: 46, cornerRadius: 12)
                    .padding(.top, 6)
            }
        }
    }

    /// Dos filas con interruptor, tres círculos y la nota al pie.
    private var sensorsCard: some View {
        SkeletonCard(height: 294) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(0..<2, id: \.self) { _ in
                    HStack(spacing: 12) {
                        SkeletonBlock(width: 18, height: 18, cornerRadius: 9)
                        VStack(alignment: .leading, spacing: 6) {
                            SkeletonBlock(width: 150, height: 12)
                            SkeletonBlock(width: 190, height: 10)
                        }
                        Spacer(minLength: 0)
                        SkeletonBlock(width: 34, height: 20, cornerRadius: 10)
                    }
                    .padding(.vertical, 12)
                }
                Rectangle()
                    .fill(Theme.border)
                    .frame(height: Layout.borderWidth)
                    .padding(.vertical, 4)
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { _ in
                            VStack(spacing: 8) {
                                SkeletonBlock(width: 56, height: 56, cornerRadius: 28)
                                SkeletonBlock(width: 40, height: 11)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        SkeletonBlock(height: 11)
                        SkeletonBlock(width: 220, height: 11)
                    }
                }
                .padding(.top, 16)
            }
        }
    }

    /// Dos filas con icono y etiqueta.
    private var actionsCard: some View {
        SkeletonCard(height: 101) {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(0..<2, id: \.self) { _ in
                    HStack(spacing: 12) {
                        SkeletonBlock(width: 16, height: 16, cornerRadius: 8)
                        SkeletonBlock(width: 150, height: 12)
                    }
                }
            }
        }
    }

    // MARK: - Piezas comunes

    private var titleLine: some View {
        SkeletonBlock(width: 132, height: 10)
    }

    private var sliderRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            SkeletonBlock(width: 64, height: 11)
            SkeletonBlock(height: 10, cornerRadius: 5)
            SkeletonBlock(width: 44, height: 10)
        }
    }
}
