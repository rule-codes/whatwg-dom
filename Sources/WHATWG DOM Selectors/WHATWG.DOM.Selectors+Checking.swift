#if Selectors
    import W3C_CSS
    import W3C_CSS_Selectors
    import WHATWG_DOM

    extension WHATWG.DOM.Selectors {

        static let live: Set<String> = [
            "active", "autofill", "buffering", "current", "focus", "focus-visible", "focus-within",
            "fullscreen", "future", "hover", "indeterminate", "modal", "muted", "past", "paused",
            "picture-in-picture", "placeholder-shown", "playing", "popover-open", "seeking", "stalled",
            "target", "target-within", "user-invalid", "user-valid", "visited", "volume-locked",
        ]

        static func checked(_ list: W3C.CSS.Selector.List) throws(Error) -> W3C.CSS.Selector.List {
            guard let selectors = try rewritten(list.selectors) else { return list }
            return W3C.CSS.Selector.List(selectors)
        }

        private static func rewritten(
            _ selectors: [W3C.CSS.Selector]
        ) throws(Error) -> [W3C.CSS.Selector]? {
            var result = selectors
            var isChanged = false
            for (index, selector) in selectors.enumerated() {
                guard let new = try rewritten(selector) else { continue }
                result[index] = new
                isChanged = true
            }
            return isChanged ? result : nil
        }

        private static func forgiven(_ selectors: [W3C.CSS.Selector]) -> [W3C.CSS.Selector]? {
            var result = selectors
            var end = 0
            var isChanged = false
            for (index, selector) in selectors.enumerated() {
                do throws(Error) {
                    let new = try rewritten(selector)
                    if new != nil || end != index {
                        result[end] = new ?? selector
                        isChanged = true
                    }
                    end += 1
                } catch {}
            }
            if end < result.count {
                result.removeSubrange(end...)
                isChanged = true
            }
            return isChanged ? result : nil
        }

        private static func rewritten(
            _ selector: W3C.CSS.Selector
        ) throws(Error) -> W3C.CSS.Selector? {
            var result = selector
            var isChanged = false
            if let head = try rewritten(selector.head) {
                result.head = head
                isChanged = true
            }
            for index in selector.tail.indices {
                guard let compound = try rewritten(selector.tail[index].compound) else { continue }
                result.tail[index].compound = compound
                isChanged = true
            }
            return isChanged ? result : nil
        }

        private static func rewritten(
            _ compound: W3C.CSS.Selector.Compound
        ) throws(Error) -> W3C.CSS.Selector.Compound? {
            var parts = compound.parts
            var isChanged = false
            for (index, part) in compound.parts.enumerated() {
                switch part {
                case .type(let type): try check(type.namespace)
                case .namespacedUniversal(let namespace): try check(namespace)
                case .attribute(let attribute): try check(attribute.namespace)

                case .pseudoClass(let pseudo):
                    guard let new = try rewritten(pseudo) else { continue }
                    parts[index] = .pseudoClass(new)
                    isChanged = true

                case .universal, .nesting, .class, .id, .pseudoElement: break
                }
            }
            return isChanged ? W3C.CSS.Selector.Compound(parts) : nil
        }

        private static func check(_ namespace: W3C.CSS.Selector.Namespace?) throws(Error) {
            if case .prefix(let prefix) = namespace { throw .undeclared(prefix: prefix) }
        }

        private static func rewritten(
            _ pseudo: W3C.CSS.Selector.Pseudo.Class
        ) throws(Error) -> W3C.CSS.Selector.Pseudo.Class? {
            let name = pseudo.name
            switch (name, pseudo.argument) {
            case ("root", nil), ("empty", nil), ("scope", nil), ("first-child", nil), ("last-child", nil),
                ("only-child", nil), ("first-of-type", nil), ("last-of-type", nil), ("only-of-type", nil),
                ("any-link", nil), ("link", nil), ("lang", .identifiers), ("nth-of-type", .nth(_, of: nil)),
                ("nth-last-of-type", .nth(_, of: nil)):
                return nil

            case ("is", .selectors(let list)), ("where", .selectors(let list)):
                return forgiven(list.selectors).map { .init(name, .selectors(W3C.CSS.Selector.List($0))) }

            case ("not", .selectors(let list)):
                return try rewritten(list.selectors).map { .init(name, .selectors(W3C.CSS.Selector.List($0))) }

            case ("nth-child", .nth(let nth, of: let list)), ("nth-last-child", .nth(let nth, of: let list)):
                guard let list, let selectors = try rewritten(list.selectors) else { return nil }
                return .init(name, .nth(nth, of: W3C.CSS.Selector.List(selectors)))

            case ("has", .relative(let relatives)):
                var result = relatives
                var isChanged = false
                for (index, relative) in relatives.enumerated() {
                    guard let selector = try rewritten(relative.selector) else { continue }
                    result[index] = .init(relative.combinator, selector)
                    isChanged = true
                }
                return isChanged ? .init(name, .relative(result)) : nil

            case (_, nil) where live.contains(name):
                return nil

            default:
                throw .unsupported(pseudoClass: name)
            }
        }
    }
#endif
