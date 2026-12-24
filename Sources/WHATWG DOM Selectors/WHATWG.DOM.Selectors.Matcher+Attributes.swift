#if Selectors
    import ASCII
    import W3C_CSS
    import W3C_CSS_Selectors
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    extension WHATWG.DOM.Selectors.Matcher {

        private static let insensitive: Set<String> = [
            "accept", "accept-charset", "align", "alink", "axis", "bgcolor", "charset", "checked",
            "clear", "codetype", "color", "compact", "declare", "defer", "dir", "direction",
            "disabled", "enctype", "face", "frame", "hreflang", "http-equiv", "lang", "language",
            "link", "media", "method", "multiple", "nohref", "noresize", "noshade", "nowrap",
            "readonly", "rel", "rev", "rules", "scope", "scrolling", "selected", "shape", "target",
            "text", "type", "valign", "valuetype", "vlink",
        ]

        func properties(of node: WHATWG.DOM.Node) -> WHATWG.DOM.Document {
            guard case .document(let document) = forest[forest.document(of: node)] else {
                return WHATWG.DOM.Document()
            }
            return document
        }

        private func isHTML(_ element: WHATWG.DOM.Element, at node: WHATWG.DOM.Node) -> Bool {
            element.name.namespace == .html && properties(of: node).kind == .html
        }

        func matches(_ element: WHATWG.DOM.Element, namespace: W3C.CSS.Selector.Namespace?) -> Bool {
            switch namespace {
            case nil, .any: true
            case .absent: element.name.namespace == nil
            case .prefix: false
            }
        }

        func matches(
            _ node: WHATWG.DOM.Node,
            _ element: WHATWG.DOM.Element,
            _ type: W3C.CSS.TypeSelector
        ) -> Bool {
            guard matches(element, namespace: type.namespace) else { return false }
            let wanted = type.element.value.utf8
            let local = element.name.local.utf8
            guard isHTML(element, at: node) else { return local.elementsEqual(wanted) }
            return local.elementsEqual(wanted.lazy.map { ASCII.Classification.isUppercase($0) ? $0 | 0x20 : $0 })
        }

        func value(_ local: String, of element: WHATWG.DOM.Element) -> String? {
            element.attributes.first { attribute in
                attribute.name.namespace == nil && attribute.name.local.utf8.elementsEqual(local.utf8)
            }?.value
        }

        private func isSame(_ left: some StringProtocol, _ right: String, at node: WHATWG.DOM.Node) -> Bool {
            guard properties(of: node).mode == .quirks else { return left.utf8.elementsEqual(right.utf8) }
            return Self.folded(String(left)).utf8.elementsEqual(Self.folded(right).utf8)
        }

        func holds(_ element: WHATWG.DOM.Element, class name: String, in node: WHATWG.DOM.Node) -> Bool {
            guard let value = value("class", of: element) else { return false }
            return value.utf8.split(whereSeparator: Self.isWhitespace).contains { token in
                isSame(String(Substring(token)), name, at: node)
            }
        }

        func holds(_ element: WHATWG.DOM.Element, id name: String, in node: WHATWG.DOM.Node) -> Bool {
            guard let value = value("id", of: element), !value.isEmpty else { return false }
            return isSame(value, name, at: node)
        }

        func matches(
            _ node: WHATWG.DOM.Node,
            _ element: WHATWG.DOM.Element,
            _ selector: W3C.CSS.AttributeSelector
        ) -> Bool {
            let html = isHTML(element, at: node)
            let name = html ? ASCII.convert(selector.attribute, to: .lower) : selector.attribute
            return element.attributes.contains { attribute in
                guard selector.namespace == .any || attribute.name.namespace == nil,
                    attribute.name.local.utf8.elementsEqual(name.utf8)
                else { return false }
                guard let wanted = selector.value, let comparison = selector.operator else { return true }
                let folds =
                    switch selector.modifier {
                    case .insensitive: true
                    case .sensitive: false
                    case nil: html && attribute.name.namespace == nil && Self.insensitive.contains(name)
                    }
                return folds
                    ? Self.compare(Self.folded(attribute.value), comparison, Self.folded(wanted))
                    : Self.compare(attribute.value, comparison, wanted)
            }
        }

        private static func compare(
            _ value: String,
            _ comparison: W3C.CSS.AttributeSelector.Operator,
            _ wanted: String
        ) -> Bool {
            let value = value.utf8
            let wanted = wanted.utf8
            switch comparison {
            case .equal: return value.elementsEqual(wanted)

            case .wordMatch:
                return !wanted.isEmpty
                    && value.split(whereSeparator: isWhitespace).contains { $0.elementsEqual(wanted) }

            case .hyphenMatch:
                return value.elementsEqual(wanted)
                    || value.starts(with: wanted) && value.dropFirst(wanted.count).first == UInt8(ascii: "-")

            case .startsWith: return !wanted.isEmpty && value.starts(with: wanted)
            case .endsWith: return !wanted.isEmpty && value.reversed().starts(with: wanted.reversed())
            case .contains: return !wanted.isEmpty && value.contains(wanted)
            }
        }

        static func folded(_ text: String) -> String {
            ASCII.convert(text, to: .lower)
        }

        private static func isWhitespace(_ unit: UInt8) -> Bool {
            unit == 0x20 || unit == 0x09 || unit == 0x0A || unit == 0x0C || unit == 0x0D
        }
    }
#endif
