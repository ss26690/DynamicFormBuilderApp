import Foundation

protocol FormDataProvider {
    func loadFormData() async throws -> Data
}

struct LocalJSONFormDataProvider: FormDataProvider {
    private let bundle: Bundle
    private let fileName: String

    init(bundle: Bundle = .main, fileName: String = "form") {
        self.bundle = bundle
        self.fileName = fileName
    }

    func loadFormData() async throws -> Data {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            throw AppError.fileNotFound
        }
        return try Data(contentsOf: url)
    }
}
