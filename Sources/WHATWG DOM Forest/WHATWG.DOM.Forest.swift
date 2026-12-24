#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Forest: Sendable {

            var slots: [Slot]

            public init() {
                slots = []
            }
        }
    }

    extension WHATWG.DOM.Forest {

        public subscript(node: WHATWG.DOM.Node) -> WHATWG.DOM.Node.Content {
            self[slot: node].content
        }

        subscript(slot node: WHATWG.DOM.Node) -> Slot {
            get { slots[Int(node.index)] }
            _modify { yield &slots[Int(node.index)] }
        }

        mutating func add(_ content: WHATWG.DOM.Node.Content, in document: WHATWG.DOM.Node?) -> WHATWG.DOM.Node {
            let node = WHATWG.DOM.Node(UInt32(slots.count))
            slots.append(Slot(content, document: document ?? node))
            return node
        }
    }
#endif
