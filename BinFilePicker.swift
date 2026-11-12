import SwiftUI
import UniformTypeIdentifiers

struct BinFilePicker: View {
    var action: (URL) -> Void

    @State private var binFilePicker = false

    var body: some View {
        Button {
            binFilePicker = true
        } label: {
            Image(systemName: "folder")
                .resizable()
                .foregroundStyle(.orange)
                .frame(width: Constant.mnemonicButtonSize, height: Constant.mnemonicButtonSize)
        }
        .fileImporter(
            isPresented: $binFilePicker,
            allowedContentTypes: [UTType.bin],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let url):
                let access = url[0].startAccessingSecurityScopedResource()
                guard !url.isEmpty, access else { return }
                defer { url[0].stopAccessingSecurityScopedResource() }
                action(url[0])
            case .failure(let error):
                break
            }
        }
    }
}

