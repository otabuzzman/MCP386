enum FsmState: Int {
    case EAX,
         ECX,
         EDX,
         EBX,
         ESP,
         EBP,
         ESI,
         EDI,
         EFLAGS,
         EIP,
         ES,
         CS,
         SS,
         DS,
         FS,
         GS,
         GDT,
         LDT,
         TR,
         IDT,
         CR0,
         CR2,
         CR3
}

extension FsmState: Identifiable {
    var id: Int { self.rawValue }
}
