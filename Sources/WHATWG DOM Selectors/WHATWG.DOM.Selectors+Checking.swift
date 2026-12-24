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
            var selectors: [W3C.CSS.Selector] = []
            selectors.reserveCapacity(list.selectors.count)
            for selector in list.selectors { selectors.append(try checked(selector)) }
            return W3C.CSS.Selector.List(selectors)
        }

        private static func checked(_ selector: W3C.CSS.Selector) throws(Error) -> W3C.CSS.Selector {
            var selector = selector
            selector.head = try checked(selector.head)
            for index in selector.tail.indices {
                selector.tail[index].compound = try checked(selector.tail[index].compound)
            }
            return selector
        }

        private static func checked(
            _ compound: W3C.CSS.Selector.Compound
        ) throws(Error) -> W3C.CSS.Selector.Compound {
            var parts: [W3C.CSS.Selector.Simple] = []
            parts.reserveCapacity(compound.parts.count)
            for part in compound.parts {
                switch part {
                case .type(let type): try check(type.namespace)
                case .namespacedUniversal(let namespace): try check(namespace)
                case .attribute(let attribute): try check(attribute.namespace)

                case .pseudoClass(let pseudo):
                    parts.append(.pseudoClass(try checked(pseudo)))
                    continue

                case .universal, .nesting, .class, .id, .pseudoElement: break
                }
                parts.append(part)
            }
            return W3C.CSS.Selector.Compound(parts)
        }

        private static func check(_ namespace: W3C.CSS.Selector.Namespace?) throws(Error) {
            if case .prefix(let prefix) = namespace { throw .undeclared(prefix: prefix) }
        }

        private static func checked(
            _ pseudo: W3C.CSS.Selector.Pseudo.Class
        ) throws(Error) -> W3C.CSS.Selector.Pseudo.Class {
            let name = pseudo.name
            switch (name, pseudo.argument) {
            case ("root", nil), ("empty", nil), ("scope", nil), ("first-child", nil), ("last-child", nil),
                ("only-child", nil), ("first-of-type", nil), ("last-of-type", nil), ("only-of-type", nil),
                ("any-link", nil), ("link", nil), ("lang", .identifiers), ("nth-of-type", .nth(_, of: nil)),
                ("nth-last-of-type", .nth(_, of: nil)):
                return pseudo

            case ("is", .selectors(let list)), ("where", .selectors(let list)):
                var kept: [W3C.CSS.Selector] = []
                kept.reserveCapacity(list.selectors.count)
                for selector in list.selectors {
                    do throws(Error) { kept.append(try checked(selector)) } catch {}
                }
                return .init(name, .selectors(W3C.CSS.Selector.List(kept)))

            case ("not", .selectors(let list)):
                return .init(name, .selectors(try checked(list)))

            case ("nth-child", .nth(let nth, of: let list)), ("nth-last-child", .nth(let nth, of: let list)):
                guard let list else { return pseudo }
                return .init(name, .nth(nth, of: try checked(list)))

            case ("has", .relative(let relatives)):
                var kept: [W3C.CSS.Selector.Relative] = []
                kept.reserveCapacity(relatives.count)
                for relative in relatives {
                    kept.append(.init(relative.combinator, try checked(relative.selector)))
                }
                return .init(name, .relative(kept))

            case (_, nil) where live.contains(name):
                return pseudo

            default:
                throw .unsupported(pseudoClass: name)
            }
        }
    }
#endif
