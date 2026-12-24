#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public func text(of node: WHATWG.DOM.Node) -> String? {
            switch self[node] {
            case .document, .doctype: return nil
            case .text(let data), .section(let data), .comment(let data): return data
            case .instruction(let instruction): return instruction.data

            case .fragment, .element:
                var text = ""
                for descendant in descendants(of: node) {
                    switch self[descendant] {
                    case .text(let data), .section(let data): text += data
                    case .document, .doctype, .fragment, .element, .instruction, .comment: continue
                    }
                }
                return text
            }
        }

        public mutating func set(text: String, of node: WHATWG.DOM.Node) {
            switch self[node] {
            case .document, .doctype: return
            case .text: self[slot: node].content = .text(text)
            case .section: self[slot: node].content = .section(text)
            case .comment: self[slot: node].content = .comment(text)

            case .instruction(var instruction):
                instruction.data = text
                self[slot: node].content = .instruction(instruction)

            case .fragment, .element:
                while let first = first(in: node) { detach(first) }
                guard !text.isEmpty else { return }
                link(create(text: text, in: node), before: nil, in: node)
            }
        }

        public mutating func normalize(_ node: WHATWG.DOM.Node) {
            var current = step(after: node, within: node)
            while let visited = current {
                guard case .text(var data) = self[visited] else {
                    current = step(after: visited, within: node)
                    continue
                }
                guard !data.isEmpty else {
                    current = skip(visited, within: node)
                    detach(visited)
                    continue
                }
                while let next = next(after: visited), case .text(let more) = self[next] {
                    data += more
                    detach(next)
                }
                self[slot: visited].content = .text(data)
                current = skip(visited, within: node)
            }
        }
    }
#endif
