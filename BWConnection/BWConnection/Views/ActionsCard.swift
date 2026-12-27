import SwiftUI

/// Acciones del producto: renombrar el auricular y ver sus detalles.
struct ActionsCard: View {
    let state: DeviceState

    @State private var showingRename = false
    @State private var showingDetails = false

    var body: some View {
        VStack(spacing: 0) {
            row(symbol: "lucide-pencil", title: "Renombrar producto") {
                showingRename = true
            }

            divider

            row(symbol: "lucide-info", title: "Detalles de producto") {
                showingDetails = true
            }

            if let error = state.writeError {
                Text(error)
                    .font(.mono)
                    .foregroundStyle(Theme.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Layout.actionRowHPadding)
                    .padding(.vertical, 8)
            }
        }
        .padding(.vertical, Layout.actionCardVPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Layout.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Layout.cardRadius)
                .strokeBorder(Theme.border, lineWidth: Layout.borderWidth)
        )
        .sheet(isPresented: $showingRename) {
            RenameSheet(state: state, isPresented: $showingRename)
        }
        .sheet(isPresented: $showingDetails) {
            ProductDetailsSheet(state: state, isPresented: $showingDetails)
        }
    }

    private func row(symbol: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(symbol)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Layout.actionIconSize, height: Layout.actionIconSize)
                    .foregroundStyle(Theme.textSecondary)

                Text(title)
                    .font(.actionTitle)
                    .foregroundStyle(Theme.textPrimary)

                Spacer(minLength: 8)

                Image("chevron-right")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Layout.actionChevronSize, height: Layout.actionChevronSize)
                    .foregroundStyle(Theme.textMuted)
            }
            .padding(.horizontal, Layout.actionRowHPadding)
            .padding(.vertical, Layout.actionRowVPadding)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.border)
            .frame(height: Layout.borderWidth)
            .padding(.horizontal, Layout.actionRowHPadding)
    }
}

/// Modal para cambiar el nombre del auricular.
private struct RenameSheet: View {
    let state: DeviceState
    @Binding var isPresented: Bool

    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            Text("RENOMBRAR PRODUCTO")
                .font(.sectionLabel)
                .tracking(Layout.sectionLabelTracking)
                .foregroundStyle(Theme.textSecondary)

            TextField("Nombre", text: $name)
                .textFieldStyle(.plain)
                .font(.fieldText)
                .foregroundStyle(Theme.textPrimary)
                .padding(.horizontal, Layout.fieldHPadding)
                .padding(.vertical, Layout.fieldVPadding)
                .background(Theme.inputBackground, in: RoundedRectangle(cornerRadius: Layout.fieldRadius))

            HStack {
                Spacer()

                Button("Cancelar") { isPresented = false }
                    .buttonStyle(.plain)
                    .foregroundStyle(Theme.textSecondary)

                Button("Guardar") {
                    let newName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    isPresented = false
                    guard !newName.isEmpty else { return }
                    Task { await state.rename(newName) }
                }
                .buttonStyle(.plain)
                .foregroundStyle(Theme.accent)
            }
            .font(.sheetButton)
        }
        .padding(Layout.sheetPadding)
        .frame(width: Layout.renameSheetWidth)
        .background(Theme.surfaceElevated)
        .onAppear { name = state.name ?? "" }
    }
}

/// Modal con los datos del producto.
private struct ProductDetailsSheet: View {
    let state: DeviceState
    @Binding var isPresented: Bool

    private var rows: [(String, String)] {
        [
            ("Modelo", state.profile.name),
            ("Nombre", state.name ?? "—"),
            ("Firmware", state.softwareVersion ?? "—"),
            ("Componentes", state.componentVersion ?? "—"),
            ("Número de serie", state.serialNumber ?? "—"),
            ("MAC", state.macAddress ?? "—"),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.cardGap) {
            HStack {
                Text("DETALLES DE PRODUCTO")
                    .font(.sectionLabel)
                    .tracking(Layout.sectionLabelTracking)
                    .foregroundStyle(Theme.textSecondary)

                Spacer()

                Button {
                    isPresented = false
                } label: {
                    Text("Cerrar")
                        .font(.sheetButton)
                        .foregroundStyle(Theme.accent)
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    HStack(alignment: .firstTextBaseline) {
                        Text(row.0)
                            .font(.body)
                            .foregroundStyle(Theme.textSection)
                            .frame(width: Layout.detailLabelWidth, alignment: .leading)

                        Text(row.1)
                            .font(.detailValue)
                            .foregroundStyle(Theme.textPrimary)
                            .textSelection(.enabled)

                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, Layout.detailRowVPadding)

                    if index < rows.count - 1 {
                        Rectangle()
                            .fill(Theme.border)
                            .frame(height: Layout.borderWidth)
                    }
                }
            }
        }
        .padding(Layout.sheetPadding)
        .frame(width: Layout.detailsSheetWidth)
        .background(Theme.surfaceElevated)
    }
}
