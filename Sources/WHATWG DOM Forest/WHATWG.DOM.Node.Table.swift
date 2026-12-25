#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Node {

        @frozen public struct Table<Value> {

            @usableFromInline var occupied: Int

            @usableFromInline var first: Int

            @usableFromInline var values: [Value?]

            public init() {
                self.occupied = 0
                self.first = 0
                self.values = []
            }
        }
    }

    extension WHATWG.DOM.Node.Table: Sendable where Value: Sendable {}

    extension WHATWG.DOM.Node.Table {

        public var count: Int { occupied }

        public var isEmpty: Bool { occupied == 0 }

        @inlinable public subscript(node: WHATWG.DOM.Node) -> Value? {
            get {
                let place = Int(node.index) - first
                return values.indices.contains(place) ? values[place] : nil
            }
            _modify {
                let place = reach(node)
                let held = values[place] != nil
                yield &values[place]
                occupied += (values[place] != nil ? 1 : 0) - (held ? 1 : 0)
            }
        }

        @inlinable mutating func reach(_ node: WHATWG.DOM.Node) -> Int {
            let index = Int(node.index)
            if values.isEmpty { first = index }
            if index < first {
                values.insert(contentsOf: repeatElement(nil, count: first - index), at: 0)
                first = index
            }
            while values.count <= index - first { values.append(nil) }
            return index - first
        }
    }

    extension WHATWG.DOM.Node.Table: Equatable where Value: Equatable {

        public static func == (left: Self, right: Self) -> Bool {
            left.count == right.count && left.entries.elementsEqual(right.entries) { $0 == $1 }
        }
    }

    extension WHATWG.DOM.Node.Table: Hashable where Value: Hashable {

        public func hash(into hasher: inout Hasher) {
            for (index, value) in entries {
                hasher.combine(index)
                hasher.combine(value)
            }
        }
    }

    extension WHATWG.DOM.Node.Table {

        private var entries: some Swift.Sequence<(Int, Value)> {
            values.indices.lazy.compactMap { place in values[place].map { (first + place, $0) } }
        }
    }
#endif
