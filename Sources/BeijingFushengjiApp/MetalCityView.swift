import MetalKit
import SwiftUI

struct MetalCityView: NSViewRepresentable {
    let pulse: Float

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero)
        view.device = MTLCreateSystemDefaultDevice()
        view.colorPixelFormat = .bgra8Unorm
        view.clearColor = MTLClearColor(red: 0.025, green: 0.04, blue: 0.055, alpha: 1)
        view.framebufferOnly = true
        // Ambient motion does not need to compete with controls at 60 FPS.
        view.preferredFramesPerSecond = 30
        view.enableSetNeedsDisplay = false
        view.isPaused = false
        view.presentsWithTransaction = false
        view.layer?.drawsAsynchronously = true
        view.delegate = context.coordinator
        context.coordinator.configure(for: view)
        return view
    }

    func updateNSView(_ view: MTKView, context: Context) {
        context.coordinator.updatePulse(pulse)
    }

    final class Coordinator: NSObject, MTKViewDelegate {
        struct Uniforms {
            var resolution: SIMD2<Float>
            var time: Float
            var pulse: Float
        }

        private var commandQueue: MTLCommandQueue?
        private var pipelineState: MTLRenderPipelineState?
        private let startedAt = CACurrentMediaTime()
        private let pulseLock = NSLock()
        private var pulse: Float = 0

        func updatePulse(_ value: Float) {
            pulseLock.lock()
            pulse = value
            pulseLock.unlock()
        }

        @MainActor
        func configure(for view: MTKView) {
            guard let device = view.device else { return }
            commandQueue = device.makeCommandQueue()

            do {
                let library = try device.makeLibrary(source: Self.shaderSource, options: nil)
                let descriptor = MTLRenderPipelineDescriptor()
                descriptor.vertexFunction = library.makeFunction(name: "cityVertex")
                descriptor.fragmentFunction = library.makeFunction(name: "cityFragment")
                descriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
                pipelineState = try device.makeRenderPipelineState(descriptor: descriptor)
            } catch {
                assertionFailure("Metal pipeline creation failed: \(error)")
            }
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            guard
                let commandQueue,
                let pipelineState,
                let pass = view.currentRenderPassDescriptor,
                let drawable = view.currentDrawable,
                let buffer = commandQueue.makeCommandBuffer(),
                let encoder = buffer.makeRenderCommandEncoder(descriptor: pass)
            else { return }

            var uniforms = Uniforms(
                resolution: SIMD2(Float(view.drawableSize.width), Float(view.drawableSize.height)),
                time: Float(CACurrentMediaTime() - startedAt),
                pulse: currentPulse()
            )
            encoder.setRenderPipelineState(pipelineState)
            encoder.setFragmentBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: 0)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            encoder.endEncoding()
            buffer.present(drawable)
            buffer.commit()
        }

        private func currentPulse() -> Float {
            pulseLock.lock()
            defer { pulseLock.unlock() }
            return pulse
        }

        private static let shaderSource = #"""
        #include <metal_stdlib>
        using namespace metal;

        struct VertexOut {
            float4 position [[position]];
            float2 uv;
        };

        struct Uniforms {
            float2 resolution;
            float time;
            float pulse;
        };

        vertex VertexOut cityVertex(uint vertexID [[vertex_id]]) {
            float2 positions[3] = {
                float2(-1.0, -1.0),
                float2( 3.0, -1.0),
                float2(-1.0,  3.0)
            };
            VertexOut out;
            out.position = float4(positions[vertexID], 0.0, 1.0);
            out.uv = positions[vertexID] * 0.5 + 0.5;
            return out;
        }

        float hash21(float2 p) {
            p = fract(p * float2(123.34, 456.21));
            p += dot(p, p + 45.32);
            return fract(p.x * p.y);
        }

        float line(float2 p, float2 a, float2 b, float width) {
            float2 pa = p - a;
            float2 ba = b - a;
            float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
            return 1.0 - smoothstep(width, width + 0.002, length(pa - ba * h));
        }

        fragment float4 cityFragment(VertexOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
            float aspect = u.resolution.x / max(u.resolution.y, 1.0);
            float2 p = in.uv;
            float2 centered = (p - 0.5) * float2(aspect, 1.0);

            float3 top = float3(0.025, 0.042, 0.058);
            float3 bottom = float3(0.008, 0.014, 0.022);
            float3 color = mix(bottom, top, smoothstep(0.0, 1.0, p.y));

            float radial = exp(-3.2 * length(centered - float2(-0.38, 0.23)));
            color += float3(0.00, 0.22, 0.22) * radial * 0.34;

            float2 grid = abs(fract(centered * float2(19.0, 14.0)) - 0.5);
            float gridLine = 1.0 - smoothstep(0.486, 0.5, max(grid.x, grid.y));
            color += float3(0.08, 0.18, 0.19) * gridLine * 0.09;

            float route = 0.0;
            route += line(centered, float2(-0.86, -0.29), float2(-0.48, 0.02), 0.006);
            route += line(centered, float2(-0.48, 0.02), float2(-0.10, -0.10), 0.006);
            route += line(centered, float2(-0.10, -0.10), float2(0.27, 0.28), 0.006);
            route += line(centered, float2(0.27, 0.28), float2(0.80, 0.08), 0.006);
            route += line(centered, float2(-0.65, 0.36), float2(-0.10, -0.10), 0.004);
            route += line(centered, float2(-0.10, -0.10), float2(0.47, -0.39), 0.004);
            color += float3(0.08, 0.92, 0.76) * min(route, 1.0) * 0.18;

            float shimmer = 0.5 + 0.5 * sin(u.time * 0.75 + centered.x * 4.0);
            float sweep = exp(-34.0 * abs(centered.x + centered.y * 0.35 - (fract(u.time * 0.045) * 2.8 - 1.4)));
            color += float3(0.14, 0.58, 0.54) * sweep * 0.06 * shimmer;

            float2 cells = floor(centered * 46.0);
            float stars = step(0.992, hash21(cells));
            stars *= 0.35 + 0.65 * sin(u.time * 1.7 + hash21(cells + 4.0) * 6.283);
            color += float3(0.32, 0.84, 0.72) * stars * 0.20;

            float pulseWave = 0.5 + 0.5 * sin(u.pulse * 2.399 + u.time * 1.1);
            color += float3(0.02, 0.16, 0.13) * radial * pulseWave * 0.08;

            float vignette = smoothstep(1.08, 0.28, length(centered * float2(0.68, 1.0)));
            color *= 0.70 + 0.30 * vignette;
            float grain = hash21(in.uv * u.resolution + floor(u.time * 20.0));
            color += (grain - 0.5) * 0.012;
            return float4(color, 1.0);
        }
        """#
    }
}
