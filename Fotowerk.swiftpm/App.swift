import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

@main
@MainActor
struct FotowerkApp: App {
    @StateObject private var editor = Editor()

    var body: some Scene {
        #if os(macOS)
        Window("Fotowerk", id: "main") {
            ContentView(editor: editor)
                .frame(minWidth: 960, minHeight: 620)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Öffnen …") { editor.openPanel() }
                    .keyboardShortcut("o")
                Button("Leere Leinwand") { editor.newBlank() }
                    .keyboardShortcut("n")
            }
            CommandGroup(replacing: .saveItem) {
                Button("Als PNG exportieren …") { editor.export(.png) }
                    .keyboardShortcut("e")
                    .disabled(editor.doc == nil)
                Button("Als JPG exportieren …") { editor.export(.jpeg) }
                    .keyboardShortcut("e", modifiers: [.command, .shift])
                    .disabled(editor.doc == nil)
            }
            CommandGroup(replacing: .undoRedo) {
                Button("Widerrufen") { editor.undo() }
                    .keyboardShortcut("z")
                    .disabled(!editor.canUndo)
                Button("Wiederholen") { editor.redo() }
                    .keyboardShortcut("z", modifiers: [.command, .shift])
                    .disabled(!editor.canRedo)
            }
            CommandMenu("Ebene") {
                Button("Duplizieren") { editor.duplicateSelected() }
                    .keyboardShortcut("d")
                    .disabled(editor.selected == nil)
                Button("Löschen") { editor.removeSelected() }
                    .keyboardShortcut(.delete)
                    .disabled(editor.selected == nil)
            }
        }
        #else
        WindowGroup {
            ContentView(editor: editor)
        }
        #endif
    }
}

/// Hauptansicht im Blattwerk-Stil. Auf breiten Fenstern (Mac, iPad quer) mit Seitenleiste,
/// auf schmalen (iPad hochkant, iPhone) mit Werkzeugleiste unten.
@MainActor
struct ContentView: View {
    @ObservedObject var editor: Editor
    @State private var dropTargeted = false

    var body: some View {
        GeometryReader { geo in
            if geo.size.width >= 940 {
                wide
            } else {
                compact
            }
        }
        .tint(teal)
        .dropDestination(for: URL.self) { urls, _ in
            guard let url = urls.first else { return false }
            editor.open(url)
            return true
        } isTargeted: { dropTargeted = $0 }
        .alert(
            "Fotowerk",
            isPresented: Binding(get: { editor.errorText != nil }, set: { if !$0 { editor.errorText = nil } })
        ) {
            Button("OK") { editor.errorText = nil }
        } message: {
            Text(editor.errorText ?? "")
        }
    }

    // MARK: Breites Layout

    private var wide: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            VStack(alignment: .leading, spacing: 0) {
                header
                Divider()
                if editor.doc == nil {
                    dropZone
                } else {
                    HStack(spacing: 0) {
                        StageView(editor: editor)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        Divider()
                        InspectorView(editor: editor)
                            .frame(width: 290)
                    }
                }
                Divider()
                HStack {
                    Text(status).font(.callout).foregroundStyle(.secondary)
                    Spacer()
                    ExportControls(editor: editor)
                }
                .padding(14)
            }
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Fotowerk", systemImage: "camera.aperture").font(.title2.bold()).foregroundStyle(teal)
            OpenControls(editor: editor)
                .controlSize(.large)
            Divider()
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Tool.allCases) { tool in
                    let active = editor.doc != nil && editor.tool == tool
                    Button { editor.tool = tool } label: {
                        HStack(alignment: .center, spacing: 9) {
                            Image(systemName: tool.icon).frame(width: 20).foregroundStyle(teal)
                            Text(tool.title)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal, 7)
                        .background(RoundedRectangle(cornerRadius: 7).fill(active ? teal.opacity(0.16) : Color.clear))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(editor.doc == nil)
                }
            }
            Spacer(minLength: 0)
            Divider()
            Button("Leere Leinwand") { editor.newBlank() }
        }
        .padding(16)
        .frame(width: 231)
        .frame(maxHeight: .infinity)
        .background(.quaternary.opacity(0.45))
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(editor.doc == nil ? "Foto bearbeiten" : editor.tool.title)
                    .font(.system(size: 26, weight: .semibold))
                Text(editor.doc == nil ? "Ein Foto öffnen oder mit einer leeren Leinwand beginnen" : editor.tool.subtitle)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            undoRedo
        }
        .padding(20)
    }

    // MARK: Schmales Layout

    private var compact: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Label("Fotowerk", systemImage: "camera.aperture").font(.headline).foregroundStyle(teal)
                Spacer()
                undoRedo
                OpenControls(editor: editor)
                ExportControls(editor: editor)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            Divider()
            if editor.doc == nil {
                dropZone
                Button("Leere Leinwand") { editor.newBlank() }
                    .padding(.bottom, 20)
            } else {
                StageView(editor: editor)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                Divider()
                InspectorView(editor: editor)
                    .frame(height: 240)
                Divider()
                HStack(spacing: 0) {
                    ForEach(Tool.allCases) { tool in
                        let active = editor.tool == tool
                        Button { editor.tool = tool } label: {
                            VStack(spacing: 3) {
                                Image(systemName: tool.icon).font(.system(size: 19))
                                Text(tool.title).font(.caption2).lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .foregroundStyle(active ? teal : Color.secondary)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(.quaternary.opacity(0.45))
            }
        }
    }

    // MARK: Gemeinsame Teile

    private var undoRedo: some View {
        HStack(spacing: 10) {
            Button { editor.undo() } label: { Image(systemName: "arrow.uturn.backward") }
                .disabled(!editor.canUndo)
                .help("Rückgängig")
            Button { editor.redo() } label: { Image(systemName: "arrow.uturn.forward") }
                .disabled(!editor.canRedo)
                .help("Wiederholen")
        }
    }

    private var status: String {
        if let notice = editor.notice { return notice }
        guard let doc = editor.doc else { return "Kein Bild geöffnet" }
        let count = doc.layers.count
        return "\(doc.base.width) × \(doc.base.height) Pixel · \(count) \(count == 1 ? "Ebene" : "Ebenen")"
    }

    private var dropZone: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(teal.opacity(dropTargeted ? 1 : 0.45), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            VStack(spacing: 14) {
                Image(systemName: "photo.on.rectangle.angled").font(.system(size: 38, weight: .light)).foregroundStyle(teal)
                Text("Foto hierher ziehen").font(.title3.weight(.semibold))
                OpenControls(editor: editor)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: Öffnen

/// Knopf zum Öffnen eines Fotos: Dateidialog auf dem Mac, Fotos oder Dateien auf dem iPad.
@MainActor
struct OpenControls: View {
    @ObservedObject var editor: Editor

    #if os(macOS)
    var body: some View {
        Button { editor.openPanel() } label: { Label("Foto öffnen …", systemImage: "photo.on.rectangle") }
    }
    #else
    @State private var pickPhoto = false
    @State private var pickFile = false
    @State private var item: PhotosPickerItem?

    var body: some View {
        Menu {
            Button { pickPhoto = true } label: { Label("Aus Fotos …", systemImage: "photo.on.rectangle") }
            Button { pickFile = true } label: { Label("Aus Dateien …", systemImage: "folder") }
        } label: {
            Label("Foto öffnen", systemImage: "photo.on.rectangle")
        }
        .menuStyle(.button)
        .buttonStyle(.bordered)
        .photosPicker(isPresented: $pickPhoto, selection: $item, matching: .images)
        .fileImporter(isPresented: $pickFile, allowedContentTypes: [.image]) { result in
            if case .success(let url) = result { editor.open(url) }
        }
        .onChange(of: item) { _, picked in
            guard let picked else { return }
            Task {
                if let data = try? await picked.loadTransferable(type: Data.self) {
                    editor.open(data: data)
                } else {
                    editor.errorText = "Dieses Foto konnte nicht geladen werden."
                }
                item = nil
            }
        }
    }
    #endif
}

// MARK: Exportieren

/// Export: Sichern-Dialog auf dem Mac, Fotos-Mediathek oder Dateien auf dem iPad.
@MainActor
struct ExportControls: View {
    @ObservedObject var editor: Editor

    #if os(macOS)
    var body: some View {
        HStack {
            Button("Als JPG …") { editor.export(.jpeg) }
            Button("Bild exportieren …") { editor.export(.png) }
                .buttonStyle(.borderedProminent)
                .tint(teal)
        }
        .disabled(editor.doc == nil)
    }
    #else
    @State private var file: ImageFile?
    @State private var type = UTType.png
    @State private var exporting = false

    var body: some View {
        Menu {
            Button { editor.saveToPhotos() } label: { Label("In Fotos sichern", systemImage: "photo") }
            Button { start(.png) } label: { Label("Als PNG-Datei …", systemImage: "doc") }
            Button { start(.jpeg) } label: { Label("Als JPG-Datei …", systemImage: "doc") }
        } label: {
            Label("Exportieren", systemImage: "square.and.arrow.up")
        }
        .menuStyle(.button)
        .buttonStyle(.borderedProminent)
        .tint(teal)
        .disabled(editor.doc == nil)
        .fileExporter(isPresented: $exporting, document: file, contentType: type, defaultFilename: "Fotowerk") { result in
            if case .failure = result { editor.errorText = "Das Bild konnte nicht gesichert werden." }
        }
    }

    private func start(_ wanted: UTType) {
        guard let data = editor.exportData(wanted) else {
            editor.errorText = "Das Bild konnte nicht gesichert werden."
            return
        }
        type = wanted
        file = ImageFile(data: data)
        exporting = true
    }
    #endif
}

/// Fertiges Bild als Datei für den Sichern-Dialog des iPads.
struct ImageFile: FileDocument {
    static var readableContentTypes: [UTType] { [.png, .jpeg] }

    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
