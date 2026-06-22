import SwiftUI

// Compatibility wrappers for macOS 26 Liquid Glass APIs, with fallbacks for macOS 13+.

extension View {
    @ViewBuilder
    func glassCircleEffect() -> some View {
        if #available(macOS 26, *) {
            glassEffect(.regular, in: .circle)
        } else {
            background(.ultraThinMaterial, in: Circle())
        }
    }

    @ViewBuilder
    func glassCapsuleEffect() -> some View {
        if #available(macOS 26, *) {
            glassEffect(.regular, in: .capsule)
        } else {
            background(.ultraThinMaterial, in: Capsule())
        }
    }

    @ViewBuilder
    func glassRectEffect(cornerRadius: CGFloat) -> some View {
        if #available(macOS 26, *) {
            glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
        } else {
            background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
        }
    }

    @ViewBuilder
    func glassRectangleEffect() -> some View {
        if #available(macOS 26, *) {
            glassEffect(.regular, in: Rectangle())
        } else {
            background(.ultraThinMaterial)
        }
    }

    @ViewBuilder
    func clearGlassRectEffect(cornerRadius: CGFloat) -> some View {
        if #available(macOS 26, *) {
            glassEffect(.clear, in: .rect(cornerRadius: cornerRadius))
        } else {
            background(.thinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius))
        }
    }

    @ViewBuilder
    func glassEffectIDCompat<ID: Hashable>(_ id: ID, in namespace: Namespace.ID) -> some View {
        if #available(macOS 26, *) {
            glassEffectID(id, in: namespace)
        } else {
            self
        }
    }

    @ViewBuilder
    func scrollSoftEdgeEffect(for edges: Edge.Set) -> some View {
        if #available(macOS 26, *) {
            scrollEdgeEffectStyle(.soft, for: edges)
        } else {
            self
        }
    }

    @ViewBuilder
    func onScrollVisibilityChangeCompat(threshold: Double, perform action: @escaping (Bool) -> Void) -> some View {
        if #available(macOS 15, *) {
            onScrollVisibilityChange(threshold: threshold, perform: action)
        } else {
            self
        }
    }

    @ViewBuilder
    func glassProminentStyle() -> some View {
        if #available(macOS 26, *) {
            buttonStyle(.glassProminent)
        } else {
            buttonStyle(.borderedProminent)
        }
    }

    @ViewBuilder
    func glassStyle() -> some View {
        if #available(macOS 26, *) {
            buttonStyle(.glass)
        } else {
            buttonStyle(.bordered)
        }
    }
}

// Wraps GlassEffectContainer on macOS 26+, falls back to a plain Group.
struct GlassContainer<Content: View>: View {
    let spacing: CGFloat?
    @ViewBuilder let content: Content

    init(spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    var body: some View {
        if #available(macOS 26, *) {
            if let spacing {
                GlassEffectContainer(spacing: spacing) { content }
            } else {
                GlassEffectContainer { content }
            }
        } else {
            content
        }
    }
}
