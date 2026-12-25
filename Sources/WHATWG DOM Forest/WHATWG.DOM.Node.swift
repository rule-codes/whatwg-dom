#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Node: Hashable, Sendable {

            @usableFromInline let index: UInt32

            init(_ index: UInt32) {
                self.index = index
            }
        }
    }
#endif
