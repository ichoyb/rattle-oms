0000000000029bb0 <oms_cli::bench::run_split::<oms_cli::write_out>>:
   29bb0:	push   %rbp
   29bb1:	push   %r15
   29bb3:	push   %r14
   29bb5:	push   %r13
   29bb7:	push   %r12
   29bb9:	push   %rbx
   29bba:	mov    %rsp,%r11
   29bbd:	sub    $0x8000,%r11
   29bc4:	sub    $0x1000,%rsp
   29bcb:	movq   $0x0,(%rsp)
   29bd3:	cmp    %r11,%rsp
   29bd6:	jne    29bc4 <oms_cli::bench::run_split::<oms_cli::write_out>+0x14>
   29bd8:	sub    $0x178,%rsp
   29bdf:	mov    %rdi,%r12
   29be2:	mov    %rcx,0x40(%rsp)
   29be7:	lea    -0x1(%rcx),%rax
   29beb:	cmp    $0x2710,%rax
   29bf1:	jae    29c6c <oms_cli::bench::run_split::<oms_cli::write_out>+0xbc>
   29bf3:	lea    0x178(%rsp),%rdi
   29bfb:	call   35680 <oms_cli::protocol::load_stream>
   29c00:	mov    0x178(%rsp),%r15
   29c08:	mov    0x180(%rsp),%r14
   29c10:	mov    0x188(%rsp),%r13
   29c18:	cmp    $0xffffffffffffffff,%r15
   29c1c:	je     29cb5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x105>
   29c22:	mov    0x1a4(%rsp),%esi
   29c29:	lea    0x178(%rsp),%rdi
   29c31:	mov    %r14,%rdx
   29c34:	mov    %r13,%rcx
   29c37:	call   320e0 <oms_cli::bench::validate_split>
   29c3c:	cmpq   $0xffffffffffffffff,0x178(%rsp)
   29c45:	je     29cd0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x120>
   29c4b:	mov    0x188(%rsp),%rax
   29c53:	mov    %rax,0x10(%r12)
   29c58:	vmovups 0x178(%rsp),%xmm0
   29c61:	vmovups %xmm0,(%r12)
   29c67:	jmp    2a5dd <oms_cli::bench::run_split::<oms_cli::write_out>+0xa2d>
   29c6c:	mov    $0x25,%edi
   29c71:	call   *0x5bfc9(%rip)        # 85c40 <_DYNAMIC+0x178>
   29c77:	test   %rax,%rax
   29c7a:	je     2a636 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa86>
   29c80:	vmovups -0x200e8(%rip),%ymm0        # 9ba0 <anon.455f06695d1778ce4868fb868d4ee402.1546.llvm.12776198589576859562+0x500>
   29c88:	vmovups %ymm0,(%rax)
   29c8c:	movabs $0x30303030313d2e2e,%rcx
   29c96:	mov    %rcx,0x1d(%rax)
   29c9a:	movq   $0x25,(%r12)
   29ca2:	mov    %rax,0x8(%r12)
   29ca7:	movq   $0x25,0x10(%r12)
   29cb0:	jmp    2a5eb <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3b>
   29cb5:	mov    0x190(%rsp),%rax
   29cbd:	mov    %r14,(%r12)
   29cc1:	mov    %r13,0x8(%r12)
   29cc6:	mov    %rax,0x10(%r12)
   29ccb:	jmp    2a5eb <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3b>
   29cd0:	mov    %r13,%rax
   29cd3:	shl    $0x4,%rax
   29cd7:	lea    (%rax,%rax,2),%rdi
   29cdb:	test   %r13,%r13
   29cde:	je     29d8c <oms_cli::bench::run_split::<oms_cli::write_out>+0x1dc>
   29ce4:	mov    %rdi,%rbp
   29ce7:	call   *0x5bf53(%rip)        # 85c40 <_DYNAMIC+0x178>
   29ced:	test   %rax,%rax
   29cf0:	je     2a646 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa96>
   29cf6:	mov    %rax,(%rsp)
   29cfa:	add    $0x2a,%rax
   29cfe:	lea    0x3d(%r14),%rcx
   29d02:	mov    %r13,%rdx
   29d05:	data16 cs nopw 0x0(%rax,%rax,1)
   29d10:	cmpb   $0x1,-0x4(%rcx)
   29d14:	ja     2a617 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa67>
   29d1a:	movzbl -0x3(%rcx),%esi
   29d1e:	cmp    $0x1,%si
   29d22:	ja     2a617 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa67>
   29d28:	movzbl -0x2(%rcx),%edi
   29d2c:	cmp    $0x3,%di
   29d30:	jae    2a617 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa67>
   29d36:	movzwl %di,%edi
   29d39:	shl    $0x8,%edi
   29d3c:	movzwl %si,%esi
   29d3f:	or     %edi,%esi
   29d41:	movzbl (%rcx),%edi
   29d44:	mov    -0x35(%rcx),%r8
   29d48:	mov    -0x25(%rcx),%r9
   29d4c:	xor    %r10d,%r10d
   29d4f:	test   %r9,%r9
   29d52:	setne  %r10b
   29d56:	mov    -0x1d(%rcx),%r11
   29d5a:	xor    %ebx,%ebx
   29d5c:	test   %r11,%r11
   29d5f:	setne  %bl
   29d62:	mov    %r10,-0x2a(%rax)
   29d66:	mov    %r9,-0x22(%rax)
   29d6a:	mov    %rbx,-0x1a(%rax)
   29d6e:	mov    %r11,-0x12(%rax)
   29d72:	mov    %r8,-0xa(%rax)
   29d76:	mov    %si,-0x2(%rax)
   29d7a:	mov    %dil,(%rax)
   29d7d:	add    $0x30,%rax
   29d81:	add    $0x40,%rcx
   29d85:	dec    %rdx
   29d88:	jne    29d10 <oms_cli::bench::run_split::<oms_cli::write_out>+0x160>
   29d8a:	jmp    29d98 <oms_cli::bench::run_split::<oms_cli::write_out>+0x1e8>
   29d8c:	mov    %rdi,%rbp
   29d8f:	mov    $0x8,%eax
   29d94:	mov    %rax,(%rsp)
   29d98:	mov    %r12,0x28(%rsp)
   29d9d:	mov    %r15,0x30(%rsp)
   29da2:	mov    %r14,0x38(%rsp)
   29da7:	movb   $0x0,0x16a(%rsp)
   29daf:	movq   $0x1,0x160(%rsp)
   29dbb:	movw   $0x200,0x168(%rsp)
   29dc5:	vmovaps -0x2076d(%rip),%ymm0        # 9660 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x350>
   29dcd:	vmovups %ymm0,0x140(%rsp)
   29dd6:	vmovaps -0x207de(%rip),%ymm0        # 9600 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x2f0>
   29dde:	vmovups %ymm0,0x100(%rsp)
   29de7:	vmovaps -0x2084f(%rip),%ymm0        # 95a0 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x290>
   29def:	vmovups %ymm0,0x120(%rsp)
   29df8:	lea    0x178(%rsp),%rdi
   29e00:	mov    $0x8000,%edx
   29e05:	xor    %esi,%esi
   29e07:	vzeroupper
   29e0a:	call   *0x5be60(%rip)        # 85c70 <_DYNAMIC+0x1a8>
   29e10:	mov    %r13,0x20(%rsp)
   29e15:	test   %r13,%r13
   29e18:	je     2a46e <oms_cli::bench::run_split::<oms_cli::write_out>+0x8be>
   29e1e:	add    (%rsp),%rbp
   29e22:	movabs $0x9e3779b97f4a7c15,%r13
   29e2c:	xor    %eax,%eax
   29e2e:	mov    0x5c1e3(%rip),%rcx        # 86018 <_DYNAMIC+0x550>
   29e35:	lea    0x80(%rsp),%r14
   29e3d:	lea    0x100(%rsp),%rbx
   29e45:	mov    0x5c1d4(%rip),%r15        # 86020 <_DYNAMIC+0x558>
   29e4c:	mov    %rbp,0xf0(%rsp)
   29e54:	mov    %rax,%rdx
   29e57:	inc    %rax
   29e5a:	mov    %rax,0xe8(%rsp)
   29e62:	mov    %rdx,0xe0(%rsp)
   29e6a:	mov    %rdx,0x58(%rsp)
   29e6f:	movq   $0x0,0x8(%rsp)
   29e78:	call   *%rcx
   29e7a:	mov    %rax,0xb8(%rsp)
   29e82:	mov    %edx,0xc0(%rsp)
   29e89:	xor    %r12d,%r12d
   29e8c:	mov    (%rsp),%r9
   29e90:	jmp    29eb5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x305>
   29e92:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
   29ea0:	add    $0x30,%r9
   29ea4:	inc    %r12
   29ea7:	mov    %rcx,0x8(%rsp)
   29eac:	cmp    %rbp,%r9
   29eaf:	je     2a2cd <oms_cli::bench::run_split::<oms_cli::write_out>+0x71d>
   29eb5:	mov    %r14,%rdi
   29eb8:	mov    %rbx,%rsi
   29ebb:	mov    %r9,0x48(%rsp)
   29ec0:	mov    %r9,%rdx
   29ec3:	call   *%r15
   29ec6:	cmpb   $0x0,0x80(%rsp)
   29ece:	je     29ef0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x340>
   29ed0:	movzbl 0x81(%rsp),%esi
   29ed8:	mov    $0xd00,%edi
   29edd:	xor    %r10d,%r10d
   29ee0:	xor    %ecx,%ecx
   29ee2:	xor    %edx,%edx
   29ee4:	xor    %eax,%eax
   29ee6:	mov    0x48(%rsp),%r9
   29eeb:	jmp    2a186 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5d6>
   29ef0:	mov    0xa8(%rsp),%rcx
   29ef8:	lea    0x1(%rcx),%rax
   29efc:	cmp    $0x1000,%rax
   29f02:	ja     2a407 <oms_cli::bench::run_split::<oms_cli::write_out>+0x857>
   29f08:	mov    0x88(%rsp),%rsi
   29f10:	test   %rcx,%rcx
   29f13:	je     2a0ca <oms_cli::bench::run_split::<oms_cli::write_out>+0x51a>
   29f19:	mov    %rax,0xf8(%rsp)
   29f21:	mov    %r12,0xb0(%rsp)
   29f29:	mov    0x98(%rsp),%rdx
   29f31:	mov    0xa0(%rsp),%r14
   29f39:	mov    %rcx,%r9
   29f3c:	neg    %r9
   29f3f:	mov    %rdx,%rax
   29f42:	neg    %rax
   29f45:	lea    -0x3(%rcx),%r10
   29f49:	imul   %rax,%r10
   29f4d:	lea    -0x2(%rcx),%r11
   29f51:	imul   %rax,%r11
   29f55:	dec    %rcx
   29f58:	imul   %rax,%rcx
   29f5c:	mov    %r9,0x50(%rsp)
   29f61:	imul   %rdx,%r9
   29f65:	shl    $0x2,%rdx
   29f69:	mov    $0x3,%edi
   29f6e:	xor    %eax,%eax
   29f70:	jmp    29fb9 <oms_cli::bench::run_split::<oms_cli::write_out>+0x409>
   29f72:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
   29f80:	mov    %rsi,0x178(%rsp,%rdi,8)
   29f88:	sub    %rsi,%r12
   29f8b:	lea    0x4(%r8),%rax
   29f8f:	mov    0x50(%rsp),%rsi
   29f94:	lea    (%rsi,%rdi,1),%rbx
   29f98:	add    $0x4,%rbx
   29f9c:	add    $0x4,%rdi
   29fa0:	add    %rdx,%r10
   29fa3:	add    %rdx,%r11
   29fa6:	add    %rdx,%rcx
   29fa9:	add    %rdx,%r9
   29fac:	mov    %r12,%rsi
   29faf:	cmp    $0x3,%rbx
   29fb3:	je     2a10f <oms_cli::bench::run_split::<oms_cli::write_out>+0x55f>
   29fb9:	cmp    $0x1003,%rdi
   29fc0:	je     2a600 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa50>
   29fc6:	mov    %rax,%r8
   29fc9:	lea    (%r9,%rsi,1),%rax
   29fcd:	cmp    %r14,%rax
   29fd0:	jb     29fd5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x425>
   29fd2:	mov    %r14,%rax
   29fd5:	mov    %rax,0x160(%rsp,%rdi,8)
   29fdd:	mov    %rsi,%r12
   29fe0:	sub    %rax,%r12
   29fe3:	mov    0x50(%rsp),%rax
   29fe8:	add    %rdi,%rax
   29feb:	cmp    $0x2,%rax
   29fef:	je     2a0f7 <oms_cli::bench::run_split::<oms_cli::write_out>+0x547>
   29ff5:	lea    (%r9,%rsi,1),%rbx
   29ff9:	mov    %r14,%r15
   29ffc:	cmp    %rbx,%r14
   29fff:	jb     2a004 <oms_cli::bench::run_split::<oms_cli::write_out>+0x454>
   2a001:	mov    %rbx,%r15
   2a004:	mov    %rsi,%rbx
   2a007:	sub    %r15,%rbx
   2a00a:	add    %rcx,%rbx
   2a00d:	cmp    %r14,%rbx
   2a010:	jb     2a015 <oms_cli::bench::run_split::<oms_cli::write_out>+0x465>
   2a012:	mov    %r14,%rbx
   2a015:	mov    %rbx,0x168(%rsp,%rdi,8)
   2a01d:	sub    %rbx,%r12
   2a020:	cmp    $0x1,%rax
   2a024:	je     2a0fd <oms_cli::bench::run_split::<oms_cli::write_out>+0x54d>
   2a02a:	lea    (%r9,%rsi,1),%rax
   2a02e:	mov    %r14,%rbx
   2a031:	cmp    %rax,%r14
   2a034:	jb     2a039 <oms_cli::bench::run_split::<oms_cli::write_out>+0x489>
   2a036:	mov    %rax,%rbx
   2a039:	lea    (%rsi,%rcx,1),%rax
   2a03d:	mov    %rax,%r15
   2a040:	sub    %rbx,%r15
   2a043:	mov    %r14,%rbp
   2a046:	cmp    %r15,%r14
   2a049:	jb     2a04e <oms_cli::bench::run_split::<oms_cli::write_out>+0x49e>
   2a04b:	mov    %r15,%rbp
   2a04e:	mov    %rsi,%r15
   2a051:	sub    %rbp,%r15
   2a054:	sub    %rbx,%r15
   2a057:	add    %r11,%r15
   2a05a:	cmp    %r14,%r15
   2a05d:	jb     2a062 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4b2>
   2a05f:	mov    %r14,%r15
   2a062:	mov    %r15,0x170(%rsp,%rdi,8)
   2a06a:	sub    %r15,%r12
   2a06d:	mov    0x50(%rsp),%rbx
   2a072:	add    %rdi,%rbx
   2a075:	je     2a109 <oms_cli::bench::run_split::<oms_cli::write_out>+0x559>
   2a07b:	lea    (%r9,%rsi,1),%r15
   2a07f:	mov    %r14,%rbx
   2a082:	cmp    %r15,%r14
   2a085:	jb     2a08a <oms_cli::bench::run_split::<oms_cli::write_out>+0x4da>
   2a087:	mov    %r15,%rbx
   2a08a:	sub    %rbx,%rax
   2a08d:	mov    %r14,%r15
   2a090:	cmp    %rax,%r14
   2a093:	jb     2a098 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4e8>
   2a095:	mov    %rax,%r15
   2a098:	lea    (%rsi,%r11,1),%rax
   2a09c:	sub    %r15,%rax
   2a09f:	sub    %rbx,%rax
   2a0a2:	mov    %r14,%rbp
   2a0a5:	cmp    %rax,%r14
   2a0a8:	jb     2a0ad <oms_cli::bench::run_split::<oms_cli::write_out>+0x4fd>
   2a0aa:	mov    %rax,%rbp
   2a0ad:	sub    %rbp,%rsi
   2a0b0:	sub    %r15,%rsi
   2a0b3:	sub    %rbx,%rsi
   2a0b6:	add    %r10,%rsi
   2a0b9:	cmp    %r14,%rsi
   2a0bc:	jb     29f80 <oms_cli::bench::run_split::<oms_cli::write_out>+0x3d0>
   2a0c2:	mov    %r14,%rsi
   2a0c5:	jmp    29f80 <oms_cli::bench::run_split::<oms_cli::write_out>+0x3d0>
   2a0ca:	mov    %rsi,0x178(%rsp)
   2a0d2:	mov    0x48(%rsp),%r9
   2a0d7:	mov    0x20(%r9),%rcx
   2a0db:	mov    $0xd02,%edi
   2a0e0:	mov    $0x1,%dl
   2a0e2:	mov    $0x1,%r10d
   2a0e8:	mov    $0x1,%esi
   2a0ed:	mov    $0x1,%eax
   2a0f2:	jmp    2a186 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5d6>
   2a0f7:	lea    0x1(%r8),%rdi
   2a0fb:	jmp    2a117 <oms_cli::bench::run_split::<oms_cli::write_out>+0x567>
   2a0fd:	mov    %rdi,%r8
   2a100:	dec    %rdi
   2a103:	add    $0xfffffffffffffffe,%r8
   2a107:	jmp    2a117 <oms_cli::bench::run_split::<oms_cli::write_out>+0x567>
   2a109:	lea    -0x1(%rdi),%r8
   2a10d:	jmp    2a117 <oms_cli::bench::run_split::<oms_cli::write_out>+0x567>
   2a10f:	or     $0x3,%r8
   2a113:	add    $0xfffffffffffffffd,%rdi
   2a117:	cmp    $0xfff,%r8
   2a11e:	mov    0xf0(%rsp),%rbp
   2a126:	lea    0x80(%rsp),%r14
   2a12e:	mov    0x48(%rsp),%r9
   2a133:	mov    0xf8(%rsp),%r10
   2a13b:	jae    2a624 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa74>
   2a141:	mov    %r12,0x178(%rsp,%rdi,8)
   2a149:	mov    0x20(%r9),%rcx
   2a14d:	mov    $0x1,%eax
   2a152:	test   %r10,%r10
   2a155:	je     2a163 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5b3>
   2a157:	mov    $0xd02,%edi
   2a15c:	mov    $0x1,%dl
   2a15e:	mov    %r10,%rsi
   2a161:	jmp    2a16f <oms_cli::bench::run_split::<oms_cli::write_out>+0x5bf>
   2a163:	mov    $0xd00,%edi
   2a168:	xor    %r10d,%r10d
   2a16b:	xor    %esi,%esi
   2a16d:	xor    %edx,%edx
   2a16f:	lea    0x100(%rsp),%rbx
   2a177:	mov    0x5bea2(%rip),%r15        # 86020 <_DYNAMIC+0x558>
   2a17e:	mov    0xb0(%rsp),%r12
   2a186:	mov    0x8(%rsp),%r8
   2a18b:	add    %r12,%r8
   2a18e:	imul   %r13,%r8
   2a192:	rorx   $0x25,%r8,%r8
   2a198:	add    %rdi,%r8
   2a19b:	imul   %r13,%r8
   2a19f:	rorx   $0x25,%r8,%rdi
   2a1a5:	add    %rax,%rdi
   2a1a8:	imul   %r13,%rdi
   2a1ac:	rorx   $0x25,%rdi,%rax
   2a1b2:	add    %rsi,%rax
   2a1b5:	imul   %r13,%rax
   2a1b9:	rorx   $0x25,%rax,%rax
   2a1bf:	add    %rcx,%rax
   2a1c2:	imul   %r13,%rax
   2a1c6:	rorx   $0x25,%rax,%rax
   2a1cc:	imul   %r13,%rax
   2a1d0:	rorx   $0x25,%rax,%rcx
   2a1d6:	test   %dl,%dl
   2a1d8:	je     29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a1de:	test   %r10,%r10
   2a1e1:	je     29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a1e7:	lea    0x0(,%r10,8),%rsi
   2a1ef:	add    $0xfffffffffffffff8,%rsi
   2a1f3:	mov    %esi,%eax
   2a1f5:	shr    $0x3,%eax
   2a1f8:	inc    %eax
   2a1fa:	and    $0x7,%eax
   2a1fd:	je     2a233 <oms_cli::bench::run_split::<oms_cli::write_out>+0x683>
   2a1ff:	shl    $0x3,%eax
   2a202:	lea    0x178(%rsp),%rdx
   2a20a:	nopw   0x0(%rax,%rax,1)
   2a210:	add    (%rdx),%rcx
   2a213:	add    $0x8,%rdx
   2a217:	imul   %r13,%rcx
   2a21b:	rorx   $0x25,%rcx,%rcx
   2a221:	add    $0xfffffffffffffff8,%rax
   2a225:	jne    2a210 <oms_cli::bench::run_split::<oms_cli::write_out>+0x660>
   2a227:	cmp    $0x38,%rsi
   2a22b:	jb     29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a231:	jmp    2a245 <oms_cli::bench::run_split::<oms_cli::write_out>+0x695>
   2a233:	lea    0x178(%rsp),%rdx
   2a23b:	cmp    $0x38,%rsi
   2a23f:	jb     29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a245:	lea    (%rsp,%r10,8),%rax
   2a249:	add    $0x178,%rax
   2a24f:	nop
   2a250:	add    (%rdx),%rcx
   2a253:	imul   %r13,%rcx
   2a257:	rorx   $0x25,%rcx,%rcx
   2a25d:	add    0x8(%rdx),%rcx
   2a261:	imul   %r13,%rcx
   2a265:	rorx   $0x25,%rcx,%rcx
   2a26b:	add    0x10(%rdx),%rcx
   2a26f:	imul   %r13,%rcx
   2a273:	rorx   $0x25,%rcx,%rcx
   2a279:	add    0x18(%rdx),%rcx
   2a27d:	imul   %r13,%rcx
   2a281:	rorx   $0x25,%rcx,%rcx
   2a287:	add    0x20(%rdx),%rcx
   2a28b:	imul   %r13,%rcx
   2a28f:	rorx   $0x25,%rcx,%rcx
   2a295:	add    0x28(%rdx),%rcx
   2a299:	imul   %r13,%rcx
   2a29d:	rorx   $0x25,%rcx,%rcx
   2a2a3:	add    0x30(%rdx),%rcx
   2a2a7:	imul   %r13,%rcx
   2a2ab:	rorx   $0x25,%rcx,%rcx
   2a2b1:	add    0x38(%rdx),%rcx
   2a2b5:	add    $0x40,%rdx
   2a2b9:	imul   %r13,%rcx
   2a2bd:	rorx   $0x25,%rcx,%rcx
   2a2c3:	cmp    %rax,%rdx
   2a2c6:	jne    2a250 <oms_cli::bench::run_split::<oms_cli::write_out>+0x6a0>
   2a2c8:	jmp    29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a2cd:	lea    0xb8(%rsp),%rdi
   2a2d5:	call   *0x5bd4d(%rip)        # 86028 <_DYNAMIC+0x560>
   2a2db:	mov    %edx,%ecx
   2a2dd:	mov    %rax,%rdx
   2a2e0:	mov    $0x3b9aca00,%eax
   2a2e5:	mulx   %rax,%rax,%rdx
   2a2ea:	mov    %ecx,%ecx
   2a2ec:	add    %rax,%rcx
   2a2ef:	adc    $0x0,%rdx
   2a2f3:	mov    %rcx,0x10(%rsp)
   2a2f8:	mov    %rdx,0x18(%rsp)
   2a2fd:	lea    0x58(%rsp),%rax
   2a302:	mov    %rax,0x80(%rsp)
   2a30a:	mov    0x5bc27(%rip),%rax        # 85f38 <_DYNAMIC+0x470>
   2a311:	mov    %rax,0x88(%rsp)
   2a319:	lea    0x8(%rsp),%rax
   2a31e:	mov    %rax,0x90(%rsp)
   2a326:	mov    0x5baeb(%rip),%rax        # 85e18 <_DYNAMIC+0x350>
   2a32d:	mov    %rax,0x98(%rsp)
   2a335:	lea    0x10(%rsp),%rax
   2a33a:	mov    %rax,0xa0(%rsp)
   2a342:	mov    0x5bb87(%rip),%rax        # 85ed0 <_DYNAMIC+0x408>
   2a349:	mov    %rax,0xa8(%rsp)
   2a351:	lea    0x60(%rsp),%rdi
   2a356:	lea    -0x244cc(%rip),%rsi        # 5e91 <anon.ccccb9d9c5d2aa24a7389c7a482dcaf9.143.llvm.7998865591765960836+0x287>
   2a35d:	mov    %r14,%rdx
   2a360:	call   *0x5b9a2(%rip)        # 85d08 <_DYNAMIC+0x240>
   2a366:	mov    0x60(%rsp),%r12
   2a36b:	mov    0x68(%rsp),%rbx
   2a370:	mov    0x70(%rsp),%rdx
   2a375:	lea    0xc8(%rsp),%rdi
   2a37d:	mov    %rbx,%rsi
   2a380:	call   310e0 <oms_cli::write_out>
   2a385:	cmpq   $0xffffffffffffffff,0xc8(%rsp)
   2a38e:	jne    2a593 <oms_cli::bench::run_split::<oms_cli::write_out>+0x9e3>
   2a394:	test   %r12,%r12
   2a397:	je     2a3a2 <oms_cli::bench::run_split::<oms_cli::write_out>+0x7f2>
   2a399:	mov    %rbx,%rdi
   2a39c:	call   *0x5b8ae(%rip)        # 85c50 <_DYNAMIC+0x188>
   2a3a2:	mov    0xe0(%rsp),%rax
   2a3aa:	cmp    0x40(%rsp),%rax
   2a3af:	mov    0xe8(%rsp),%rax
   2a3b7:	mov    0x5bc5a(%rip),%rcx        # 86018 <_DYNAMIC+0x550>
   2a3be:	lea    0x100(%rsp),%rbx
   2a3c6:	mov    0x5bc53(%rip),%r15        # 86020 <_DYNAMIC+0x558>
   2a3cd:	jne    29e54 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2a4>
   2a3d3:	mov    0x28(%rsp),%rax
   2a3d8:	movq   $0xffffffffffffffff,(%rax)
   2a3df:	cmpq   $0x0,0x20(%rsp)
   2a3e5:	je     2a3f1 <oms_cli::bench::run_split::<oms_cli::write_out>+0x841>
   2a3e7:	mov    (%rsp),%rdi
   2a3eb:	call   *0x5b85f(%rip)        # 85c50 <_DYNAMIC+0x188>
   2a3f1:	cmpq   $0x0,0x30(%rsp)
   2a3f7:	mov    0x38(%rsp),%rdi
   2a3fc:	jne    2a5e5 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa35>
   2a402:	jmp    2a5eb <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3b>
   2a407:	movb   $0x1d,0x10(%rsp)
   2a40c:	lea    0x10(%rsp),%rax
   2a411:	mov    %rax,0xc8(%rsp)
   2a419:	lea    0xbc80(%rip),%rax        # 360a0 <<oms_core::types::DenyReason as core::fmt::Debug>::fmt>
   2a420:	mov    %rax,0xd0(%rsp)
   2a428:	lea    -0x2530e(%rip),%rsi        # 5121 <anon.b73d686095d6ff76eca06c7da792cfe3.102.llvm.4198764712896087587+0x4c>
   2a42f:	lea    0x60(%rsp),%rdi
   2a434:	lea    0xc8(%rsp),%rdx
   2a43c:	call   *0x5b8c6(%rip)        # 85d08 <_DYNAMIC+0x240>
   2a442:	mov    0x70(%rsp),%rax
   2a447:	vmovaps 0x60(%rsp),%xmm0
   2a44d:	mov    0x28(%rsp),%rcx
   2a452:	vmovups %xmm0,(%rcx)
   2a456:	mov    %rax,0x10(%rcx)
   2a45a:	mov    0x38(%rsp),%r14
   2a45f:	mov    0x30(%rsp),%r15
   2a464:	mov    0x20(%rsp),%r12
   2a469:	jmp    2a5ce <oms_cli::bench::run_split::<oms_cli::write_out>+0xa1e>
   2a46e:	incq   0x40(%rsp)
   2a473:	xor    %r14d,%r14d
   2a476:	lea    0x80(%rsp),%rbp
   2a47e:	mov    0x5b883(%rip),%r15        # 85d08 <_DYNAMIC+0x240>
   2a485:	lea    0xc8(%rsp),%r13
   2a48d:	jmp    2a49e <oms_cli::bench::run_split::<oms_cli::write_out>+0x8ee>
   2a48f:	nop
   2a490:	inc    %r14
   2a493:	cmp    %r14,0x40(%rsp)
   2a498:	je     2a3d3 <oms_cli::bench::run_split::<oms_cli::write_out>+0x823>
   2a49e:	mov    %r14,0x58(%rsp)
   2a4a3:	movq   $0x0,0x8(%rsp)
   2a4ac:	call   *0x5bb66(%rip)        # 86018 <_DYNAMIC+0x550>
   2a4b2:	mov    %rax,0xb8(%rsp)
   2a4ba:	mov    %edx,0xc0(%rsp)
   2a4c1:	lea    0xb8(%rsp),%rdi
   2a4c9:	call   *0x5bb59(%rip)        # 86028 <_DYNAMIC+0x560>
   2a4cf:	mov    %edx,%ecx
   2a4d1:	mov    %rax,%rdx
   2a4d4:	mov    $0x3b9aca00,%eax
   2a4d9:	mulx   %rax,%rax,%rdx
   2a4de:	mov    %ecx,%ecx
   2a4e0:	add    %rax,%rcx
   2a4e3:	adc    $0x0,%rdx
   2a4e7:	mov    %rcx,0x10(%rsp)
   2a4ec:	mov    %rdx,0x18(%rsp)
   2a4f1:	lea    0x58(%rsp),%rax
   2a4f6:	mov    %rax,0x80(%rsp)
   2a4fe:	mov    0x5ba33(%rip),%rax        # 85f38 <_DYNAMIC+0x470>
   2a505:	mov    %rax,0x88(%rsp)
   2a50d:	lea    0x8(%rsp),%rax
   2a512:	mov    %rax,0x90(%rsp)
   2a51a:	mov    0x5b8f7(%rip),%rax        # 85e18 <_DYNAMIC+0x350>
   2a521:	mov    %rax,0x98(%rsp)
   2a529:	lea    0x10(%rsp),%rax
   2a52e:	mov    %rax,0xa0(%rsp)
   2a536:	mov    0x5b993(%rip),%rax        # 85ed0 <_DYNAMIC+0x408>
   2a53d:	mov    %rax,0xa8(%rsp)
   2a545:	lea    0x60(%rsp),%rdi
   2a54a:	lea    -0x246c0(%rip),%rsi        # 5e91 <anon.ccccb9d9c5d2aa24a7389c7a482dcaf9.143.llvm.7998865591765960836+0x287>
   2a551:	mov    %rbp,%rdx
   2a554:	call   *%r15
   2a557:	mov    0x60(%rsp),%r12
   2a55c:	mov    0x68(%rsp),%rbx
   2a561:	mov    0x70(%rsp),%rdx
   2a566:	mov    %r13,%rdi
   2a569:	mov    %rbx,%rsi
   2a56c:	call   310e0 <oms_cli::write_out>
   2a571:	cmpq   $0xffffffffffffffff,0xc8(%rsp)
   2a57a:	jne    2a593 <oms_cli::bench::run_split::<oms_cli::write_out>+0x9e3>
   2a57c:	test   %r12,%r12
   2a57f:	je     2a490 <oms_cli::bench::run_split::<oms_cli::write_out>+0x8e0>
   2a585:	mov    %rbx,%rdi
   2a588:	call   *0x5b6c2(%rip)        # 85c50 <_DYNAMIC+0x188>
   2a58e:	jmp    2a490 <oms_cli::bench::run_split::<oms_cli::write_out>+0x8e0>
   2a593:	mov    0xd8(%rsp),%rax
   2a59b:	mov    0x28(%rsp),%rcx
   2a5a0:	mov    %rax,0x10(%rcx)
   2a5a4:	vmovups 0xc8(%rsp),%xmm0
   2a5ad:	vmovups %xmm0,(%rcx)
   2a5b1:	test   %r12,%r12
   2a5b4:	mov    0x38(%rsp),%r14
   2a5b9:	mov    0x30(%rsp),%r15
   2a5be:	mov    0x20(%rsp),%r12
   2a5c3:	je     2a5ce <oms_cli::bench::run_split::<oms_cli::write_out>+0xa1e>
   2a5c5:	mov    %rbx,%rdi
   2a5c8:	call   *0x5b682(%rip)        # 85c50 <_DYNAMIC+0x188>
   2a5ce:	test   %r12,%r12
   2a5d1:	je     2a5dd <oms_cli::bench::run_split::<oms_cli::write_out>+0xa2d>
   2a5d3:	mov    (%rsp),%rdi
   2a5d7:	call   *0x5b673(%rip)        # 85c50 <_DYNAMIC+0x188>
   2a5dd:	test   %r15,%r15
   2a5e0:	je     2a5eb <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3b>
   2a5e2:	mov    %r14,%rdi
   2a5e5:	call   *0x5b665(%rip)        # 85c50 <_DYNAMIC+0x188>
   2a5eb:	add    $0x8178,%rsp
   2a5f2:	pop    %rbx
   2a5f3:	pop    %r12
   2a5f5:	pop    %r13
   2a5f7:	pop    %r14
   2a5f9:	pop    %r15
   2a5fb:	pop    %rbp
   2a5fc:	vzeroupper
   2a5ff:	ret
   2a600:	lea    0x59fa9(%rip),%rdx        # 845b0 <anon.896cc437d3169de6eb549c0f432436cd.7.llvm.17658130469424924085>
   2a607:	mov    $0x1000,%edi
   2a60c:	mov    $0x1000,%esi
   2a611:	call   *0x5b681(%rip)        # 85c98 <_DYNAMIC+0x1d0>
   2a617:	lea    0x59df2(%rip),%rdi        # 84410 <anon.455f06695d1778ce4868fb868d4ee402.1812.llvm.12776198589576859562+0x4d8>
   2a61e:	call   *0x5b7fc(%rip)        # 85e20 <_DYNAMIC+0x358>
   2a624:	lea    0x59f85(%rip),%rdx        # 845b0 <anon.896cc437d3169de6eb549c0f432436cd.7.llvm.17658130469424924085>
   2a62b:	mov    $0x1000,%esi
   2a630:	call   *0x5b662(%rip)        # 85c98 <_DYNAMIC+0x1d0>
   2a636:	mov    $0x1,%edi
   2a63b:	mov    $0x25,%esi
   2a640:	call   *0x5b642(%rip)        # 85c88 <_DYNAMIC+0x1c0>
   2a646:	mov    $0x8,%edi
   2a64b:	mov    %rbp,%rsi
   2a64e:	call   *0x5b634(%rip)        # 85c88 <_DYNAMIC+0x1c0>
   2a654:	int3
   2a655:	int3
   2a656:	int3
   2a657:	int3
   2a658:	int3
   2a659:	int3
   2a65a:	int3
   2a65b:	int3
   2a65c:	int3
   2a65d:	int3
   2a65e:	int3
   2a65f:	int3
