#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Node {

        public enum Content: Sendable {
            case document(WHATWG.DOM.Document)
            case doctype(WHATWG.DOM.Doctype)
            case fragment
            case element(WHATWG.DOM.Element)
            case text(String)
            case section(String)
            case instruction(WHATWG.DOM.Instruction)
            case comment(String)
        }
    }

    extension WHATWG.DOM.Node.Content: Hashable {

        public static func == (left: Self, right: Self) -> Bool {
            switch (left, right) {
            case (.document(let left), .document(let right)): left == right
            case (.doctype(let left), .doctype(let right)): left == right
            case (.fragment, .fragment): true
            case (.element(let left), .element(let right)): left == right
            case (.text(let left), .text(let right)): left.isIdentical(to: right)
            case (.section(let left), .section(let right)): left.isIdentical(to: right)
            case (.instruction(let left), .instruction(let right)): left == right
            case (.comment(let left), .comment(let right)): left.isIdentical(to: right)
            default: false
            }
        }
    }

    extension WHATWG.DOM.Node.Content {

        var isDocument: Bool {
            if case .document = self { true } else { false }
        }

        var isDoctype: Bool {
            if case .doctype = self { true } else { false }
        }

        var isFragment: Bool {
            if case .fragment = self { true } else { false }
        }

        var isElement: Bool {
            if case .element = self { true } else { false }
        }

        var isText: Bool {
            switch self {
            case .text, .section: true
            case .document, .doctype, .fragment, .element, .instruction, .comment: false
            }
        }
    }
#endif
