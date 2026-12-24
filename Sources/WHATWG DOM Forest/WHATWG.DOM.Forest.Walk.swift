#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public struct Walk: Sendable {

            let forest: WHATWG.DOM.Forest
            let axis: Axis
            var node: WHATWG.DOM.Node?

            init(_ forest: WHATWG.DOM.Forest, _ axis: Axis, from node: WHATWG.DOM.Node?) {
                self.forest = forest
                self.axis = axis
                self.node = node
            }
        }
    }

    extension WHATWG.DOM.Forest.Walk: Swift.Sequence, IteratorProtocol {

        public mutating func next() -> WHATWG.DOM.Node? {
            guard let current = node else { return nil }
            node =
                switch axis {
                case .siblings: forest.next(after: current)
                case .subtree(let root): forest.step(after: current, within: root)
                case .ancestors: forest.parent(of: current)
                case .following: forest.step(after: current, within: nil)
                case .preceding: forest.step(before: current)
                }
            return current
        }
    }
#endif
