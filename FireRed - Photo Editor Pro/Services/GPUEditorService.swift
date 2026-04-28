import Foundation
import Combine
import SwiftUI
import UIKit

// FireRed local-GPU bridge.
// Talks to a Stable Diffusion / AUTOMATIC1111-compatible WebUI on the LAN
// (e.g. http://192.168.68.53:7860) for AI editing operations.
enum AIOperation: String {
    case removeBackground   = "remove_bg"
    case upscale            = "upscale"
    case portraitRetouch    = "portrait"
    case colorize           = "colorize"
    case removeObject       = "inpaint"
    case styleTransfer      = "style"
}

struct GPUEditResult {
    let image: UIImage
    let durationMs: Int
}

enum GPUEditError: Error {
    case invalidImage
    case unreachable(String)
    case decodeFailed
    case server(Int, String)
}

@MainActor
final class GPUEditorService: ObservableObject {
    static let shared = GPUEditorService()

    // The local LAN URL is fastest when on the same network.
    // The Cloudflare tunnel URL works from anywhere (cellular, away from home).
    // ping() chooses the LAN endpoint when available, otherwise falls back to the tunnel.
    static let lanEndpoint: URL    = URL(string: "http://192.168.68.53:7860")!
    static let tunnelEndpoint: URL = URL(string: "https://species-dense-blanket-printers.trycloudflare.com")!

    @Published var endpoint: URL = GPUEditorService.tunnelEndpoint
    @Published var isReachable: Bool = false
    @Published var lastError: String? = nil

    private let endpointDefaultsKey = "fr.gpu.endpoint"

    init() {
        if let stored = UserDefaults.standard.string(forKey: endpointDefaultsKey),
           let url = URL(string: stored) {
            endpoint = url
        }
    }

    func setEndpoint(_ url: URL) {
        endpoint = url
        UserDefaults.standard.set(url.absoluteString, forKey: endpointDefaultsKey)
    }

    private lazy var session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 30
        cfg.timeoutIntervalForResource = 120
        cfg.waitsForConnectivity = false
        return URLSession(configuration: cfg)
    }()

    func ping() async {
        var req = URLRequest(url: endpoint)
        req.httpMethod = "GET"
        req.timeoutInterval = 4
        if let (_, resp) = try? await session.data(for: req),
           let http = resp as? HTTPURLResponse, http.statusCode < 500 {
            isReachable = true
            lastError = nil
        } else {
            isReachable = false
            lastError = "Sunucuya ulaşılamadı"
        }
    }

    // The backend is a Gradio app exposing POST /gradio_api/api/infer with positional args:
    //   [images_b64_json, prompt, seed, randomize_seed, guidance_scale, steps]
    // images_b64_json must be a JSON-encoded string of a list of PNG base64 images.
    // Response: {"data": [{"url": "<server>/gradio_api/file=...png", ...}, seed]}
    func img2img(image: UIImage, prompt: String, denoise: Double = 0.6) async throws -> GPUEditResult {
        guard let pngData = image.pngData() ?? image.jpegData(compressionQuality: 0.95).flatMap({ UIImage(data: $0)?.pngData() })
        else { throw GPUEditError.invalidImage }

        let pngB64 = pngData.base64EncodedString()
        let imagesB64Json = try String(
            data: JSONSerialization.data(withJSONObject: [pngB64]),
            encoding: .utf8
        ) ?? "[]"

        // Map our 0.2…0.9 "denoise" slider to guidance_scale 1…6 for distilled FLUX-style models.
        let guidance = max(1.0, min(10.0, 1.0 + denoise * 5.0))

        let payload: [String: Any] = [
            "data": [
                imagesB64Json,
                prompt,
                0,           // seed
                true,        // randomize_seed
                guidance,
                4            // steps
            ]
        ]

        let url = endpoint.appendingPathComponent("/gradio_api/api/infer")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 180
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let started = Date()

        let (responseData, response): (Data, URLResponse)
        do {
            (responseData, response) = try await session.data(for: req)
        } catch {
            throw GPUEditError.unreachable(error.localizedDescription)
        }

        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            let snippet = String(data: responseData.prefix(180), encoding: .utf8) ?? "?"
            throw GPUEditError.server(http.statusCode, snippet)
        }

        guard
            let json = try JSONSerialization.jsonObject(with: responseData) as? [String: Any],
            let dataArr = json["data"] as? [Any],
            let first = dataArr.first as? [String: Any]
        else {
            throw GPUEditError.decodeFailed
        }

        // Prefer the absolute URL; fall back to "path" served via /gradio_api/file=
        let resultURL: URL = {
            if let s = first["url"] as? String, let u = URL(string: s) {
                return rewriteToEndpoint(u)
            }
            if let path = first["path"] as? String,
               let u = URL(string: endpoint.absoluteString + "/gradio_api/file=" + path) {
                return u
            }
            return endpoint
        }()

        let (imgBytes, _) = try await session.data(from: resultURL)
        guard let result = UIImage(data: imgBytes) else { throw GPUEditError.decodeFailed }

        let ms = Int(Date().timeIntervalSince(started) * 1000)
        return GPUEditResult(image: result, durationMs: ms)
    }

    // The Gradio response embeds an internal 127.0.0.1 host; swap it for our reachable endpoint.
    private func rewriteToEndpoint(_ raw: URL) -> URL {
        guard var comps = URLComponents(url: raw, resolvingAgainstBaseURL: false) else { return raw }
        guard let endpointComps = URLComponents(url: endpoint, resolvingAgainstBaseURL: false) else { return raw }
        comps.scheme = endpointComps.scheme
        comps.host   = endpointComps.host
        comps.port   = endpointComps.port
        return comps.url ?? raw
    }

    private func postJSON(path: String, payload: [String: Any]) async throws -> GPUEditResult {
        let url = endpoint.appendingPathComponent(path)
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 120
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let started = Date()

        let (responseData, response): (Data, URLResponse)
        do {
            (responseData, response) = try await session.data(for: req)
        } catch {
            throw GPUEditError.unreachable(error.localizedDescription)
        }

        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            let snippet = String(data: responseData.prefix(180), encoding: .utf8) ?? "?"
            throw GPUEditError.server(http.statusCode, snippet)
        }

        let json = try? JSONSerialization.jsonObject(with: responseData) as? [String: Any]
        let imageB64 =
            (json?["image"] as? String) ??
            ((json?["images"] as? [String])?.first) ??
            (json?["data"] as? String) ?? ""

        let cleaned = imageB64.split(separator: ",").last.map(String.init) ?? imageB64
        guard let bytes = Data(base64Encoded: cleaned),
              let result = UIImage(data: bytes) else {
            throw GPUEditError.decodeFailed
        }
        let ms = Int(Date().timeIntervalSince(started) * 1000)
        return GPUEditResult(image: result, durationMs: ms)
    }

    func process(image: UIImage, op: AIOperation, params: [String: Any] = [:]) async throws -> GPUEditResult {
        guard let data = image.jpegData(compressionQuality: 0.92) else { throw GPUEditError.invalidImage }
        let b64 = data.base64EncodedString()

        let path: String
        var payload: [String: Any] = ["init_images": [b64]]
        switch op {
        case .removeBackground:
            path = "/sdapi/v1/extra-single-image"
            payload = ["image": b64, "remove_background": true]
        case .upscale:
            path = "/sdapi/v1/extra-single-image"
            payload = ["image": b64, "upscaling_resize": params["scale"] ?? 4, "upscaler_1": "R-ESRGAN 4x+"]
        case .portraitRetouch:
            path = "/sdapi/v1/img2img"
            payload["prompt"] = params["prompt"] ?? "portrait retouch, smooth skin, natural light"
            payload["denoising_strength"] = 0.32
        case .colorize:
            path = "/sdapi/v1/img2img"
            payload["prompt"] = "colorize black and white photo, photorealistic, natural colors"
            payload["denoising_strength"] = 0.5
        case .removeObject:
            path = "/sdapi/v1/img2img"
            payload["prompt"] = "clean background, seamless"
            payload["mask"] = params["mask"]
            payload["inpainting_fill"] = 1
            payload["denoising_strength"] = 0.85
        case .styleTransfer:
            path = "/sdapi/v1/img2img"
            payload["prompt"] = params["style"] ?? "in the style of vibrant illustration"
            payload["denoising_strength"] = 0.6
        }

        let url = endpoint.appendingPathComponent(path)
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let started = Date()

        let (responseData, response): (Data, URLResponse)
        do {
            (responseData, response) = try await session.data(for: req)
        } catch {
            throw GPUEditError.unreachable(error.localizedDescription)
        }

        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            let snippet = String(data: responseData.prefix(180), encoding: .utf8) ?? "?"
            throw GPUEditError.server(http.statusCode, snippet)
        }

        let json = try? JSONSerialization.jsonObject(with: responseData) as? [String: Any]
        let imageB64 =
            (json?["image"] as? String) ??
            ((json?["images"] as? [String])?.first) ??
            (json?["data"] as? String) ?? ""

        guard let bytes = Data(base64Encoded: imageB64.split(separator: ",").last.map(String.init) ?? imageB64),
              let result = UIImage(data: bytes) else {
            throw GPUEditError.decodeFailed
        }

        let ms = Int(Date().timeIntervalSince(started) * 1000)
        return GPUEditResult(image: result, durationMs: ms)
    }
}
