#if Selectors
    import WHATWG_DOM
    import WHATWG_DOM_Forest

    extension WHATWG.DOM.Selectors.Matcher {

        private func language(of node: WHATWG.DOM.Node) -> String? {
            var current: WHATWG.DOM.Node? = node
            while let candidate = current {
                if case .element(let element) = forest[candidate] {
                    if let language = forest.attribute("lang", in: .xml, of: candidate) { return language }
                    if element.name.namespace == .html || element.name.namespace == .svg,
                        let language = value("lang", of: element)
                    {
                        return language
                    }
                }
                current = forest.parent(of: candidate)
            }
            return nil
        }

        func isLanguage(_ node: WHATWG.DOM.Node, in ranges: [String]) -> Bool {
            let language = Self.folded(language(of: node) ?? "")
            return ranges.contains { range in
                range.isEmpty || language.isEmpty
                    ? range.isEmpty && language.isEmpty
                    : Self.filters(language, by: Self.folded(range))
            }
        }

        private static func filters(_ tag: String, by range: String) -> Bool {
            let subtags = tag.utf8.split(separator: UInt8(ascii: "-"), omittingEmptySubsequences: false)
            let wanted = range.utf8.split(separator: UInt8(ascii: "-"), omittingEmptySubsequences: false)
            let wildcard = "*".utf8
            guard let first = wanted.first, let primary = subtags.first,
                first.elementsEqual(wildcard) || first.elementsEqual(primary)
            else { return false }
            var position = subtags.index(after: subtags.startIndex)
            for subrange in wanted.dropFirst() where !subrange.elementsEqual(wildcard) {
                while true {
                    guard position < subtags.endIndex else { return false }
                    let subtag = subtags[position]
                    position += 1
                    if subtag.elementsEqual(subrange) { break }
                    if subtag.count == 1 { return false }
                }
            }
            return true
        }
    }
#endif
