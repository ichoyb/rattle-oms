0000000000029ab0 <oms_cli::bench::run_split::<oms_cli::write_out>>:
   29ab0:	push   %rbp
   29ab1:	push   %r15
   29ab3:	push   %r14
   29ab5:	push   %r13
   29ab7:	push   %r12
   29ab9:	push   %rbx
   29aba:	mov    %rsp,%r11
   29abd:	sub    $0x8000,%r11
   29ac4:	sub    $0x1000,%rsp
   29acb:	movq   $0x0,(%rsp)
   29ad3:	cmp    %r11,%rsp
   29ad6:	jne    29ac4 <oms_cli::bench::run_split::<oms_cli::write_out>+0x14>
   29ad8:	sub    $0x188,%rsp
   29adf:	mov    %rdi,%rbx
   29ae2:	mov    %rcx,0x50(%rsp)
   29ae7:	lea    -0x1(%rcx),%rax
   29aeb:	cmp    $0x2710,%rax
   29af1:	jae    29b6f <oms_cli::bench::run_split::<oms_cli::write_out>+0xbf>
   29af3:	lea    0x188(%rsp),%rdi
   29afb:	call   358a0 <oms_cli::protocol::load_stream>
   29b00:	mov    0x188(%rsp),%rax
   29b08:	mov    0x190(%rsp),%rdx
   29b10:	mov    0x198(%rsp),%r14
   29b18:	cmp    $0xffffffffffffffff,%rax
   29b1c:	je     29bb5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x105>
   29b22:	mov    %rax,0xa8(%rsp)
   29b2a:	mov    0x1b4(%rsp),%esi
   29b31:	lea    0x188(%rsp),%rdi
   29b39:	mov    %rdx,0x48(%rsp)
   29b3e:	mov    %r14,%rcx
   29b41:	call   31d00 <oms_cli::bench::validate_split>
   29b46:	cmpq   $0xffffffffffffffff,0x188(%rsp)
   29b4f:	je     29bcd <oms_cli::bench::run_split::<oms_cli::write_out>+0x11d>
   29b51:	mov    0x198(%rsp),%rax
   29b59:	mov    %rax,0x10(%rbx)
   29b5d:	vmovups 0x188(%rsp),%xmm0
   29b66:	vmovups %xmm0,(%rbx)
   29b6a:	jmp    2a4c2 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa12>
   29b6f:	mov    $0x25,%edi
   29b74:	call   *0x5bffe(%rip)        # 85b78 <_DYNAMIC+0x250>
   29b7a:	test   %rax,%rax
   29b7d:	je     2a4fa <oms_cli::bench::run_split::<oms_cli::write_out>+0xa4a>
   29b83:	vmovups -0x2007f(%rip),%ymm0        # 9b0c <anon.455f06695d1778ce4868fb868d4ee402.1546.llvm.12776198589576859562+0x50c>
   29b8b:	vmovups %ymm0,(%rax)
   29b8f:	movabs $0x30303030313d2e2e,%rcx
   29b99:	mov    %rcx,0x1d(%rax)
   29b9d:	movq   $0x25,(%rbx)
   29ba4:	mov    %rax,0x8(%rbx)
   29ba8:	movq   $0x25,0x10(%rbx)
   29bb0:	jmp    2a4d8 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa28>
   29bb5:	mov    0x1a0(%rsp),%rax
   29bbd:	mov    %rdx,(%rbx)
   29bc0:	mov    %r14,0x8(%rbx)
   29bc4:	mov    %rax,0x10(%rbx)
   29bc8:	jmp    2a4d8 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa28>
   29bcd:	mov    %r14,%rax
   29bd0:	shl    $0x4,%rax
   29bd4:	lea    (%rax,%rax,2),%r15
   29bd8:	mov    %r14,0x20(%rsp)
   29bdd:	test   %r14,%r14
   29be0:	mov    %rbx,0x40(%rsp)
   29be5:	je     29c9c <oms_cli::bench::run_split::<oms_cli::write_out>+0x1ec>
   29beb:	mov    %r15,%rdi
   29bee:	call   *0x5bf84(%rip)        # 85b78 <_DYNAMIC+0x250>
   29bf4:	test   %rax,%rax
   29bf7:	je     2a50a <oms_cli::bench::run_split::<oms_cli::write_out>+0xa5a>
   29bfd:	mov    %rax,0x8(%rsp)
   29c02:	add    $0x2a,%rax
   29c06:	mov    0x48(%rsp),%rcx
   29c0b:	add    $0x3d,%rcx
   29c0f:	mov    0x20(%rsp),%rdx
   29c14:	data16 data16 cs nopw 0x0(%rax,%rax,1)
   29c20:	cmpb   $0x1,-0x4(%rcx)
   29c24:	ja     2a4ed <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3d>
   29c2a:	movzbl -0x3(%rcx),%esi
   29c2e:	cmp    $0x1,%si
   29c32:	ja     2a4ed <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3d>
   29c38:	movzbl -0x2(%rcx),%edi
   29c3c:	cmp    $0x3,%di
   29c40:	jae    2a4ed <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3d>
   29c46:	movzwl %di,%edi
   29c49:	shl    $0x8,%edi
   29c4c:	movzwl %si,%esi
   29c4f:	or     %edi,%esi
   29c51:	movzbl (%rcx),%edi
   29c54:	mov    -0x35(%rcx),%r8
   29c58:	mov    -0x25(%rcx),%r9
   29c5c:	xor    %r10d,%r10d
   29c5f:	test   %r9,%r9
   29c62:	setne  %r10b
   29c66:	mov    -0x1d(%rcx),%r11
   29c6a:	xor    %ebx,%ebx
   29c6c:	test   %r11,%r11
   29c6f:	setne  %bl
   29c72:	mov    %r10,-0x2a(%rax)
   29c76:	mov    %r9,-0x22(%rax)
   29c7a:	mov    %rbx,-0x1a(%rax)
   29c7e:	mov    %r11,-0x12(%rax)
   29c82:	mov    %r8,-0xa(%rax)
   29c86:	mov    %si,-0x2(%rax)
   29c8a:	mov    %dil,(%rax)
   29c8d:	add    $0x30,%rax
   29c91:	add    $0x40,%rcx
   29c95:	dec    %rdx
   29c98:	jne    29c20 <oms_cli::bench::run_split::<oms_cli::write_out>+0x170>
   29c9a:	jmp    29ca6 <oms_cli::bench::run_split::<oms_cli::write_out>+0x1f6>
   29c9c:	mov    $0x8,%eax
   29ca1:	mov    %rax,0x8(%rsp)
   29ca6:	movb   $0x0,0x17a(%rsp)
   29cae:	movq   $0x1,0x170(%rsp)
   29cba:	movw   $0x200,0x178(%rsp)
   29cc4:	vmovaps -0x2070c(%rip),%ymm0        # 95c0 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x350>
   29ccc:	vmovups %ymm0,0x150(%rsp)
   29cd5:	vmovaps -0x2077d(%rip),%ymm0        # 9560 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x2f0>
   29cdd:	vmovups %ymm0,0x110(%rsp)
   29ce6:	vmovaps -0x207ee(%rip),%ymm0        # 9500 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x290>
   29cee:	vmovups %ymm0,0x130(%rsp)
   29cf7:	lea    0x188(%rsp),%rdi
   29cff:	mov    $0x8000,%edx
   29d04:	xor    %esi,%esi
   29d06:	vzeroupper
   29d09:	call   *0x5be91(%rip)        # 85ba0 <_DYNAMIC+0x278>
   29d0f:	cmpq   $0x0,0x20(%rsp)
   29d15:	je     2a35f <oms_cli::bench::run_split::<oms_cli::write_out>+0x8af>
   29d1b:	add    0x8(%rsp),%r15
   29d20:	movabs $0x9e3779b97f4a7c15,%rbp
   29d2a:	xor    %eax,%eax
   29d2c:	mov    0x5c145(%rip),%rcx        # 85e78 <_DYNAMIC+0x550>
   29d33:	lea    0x60(%rsp),%r13
   29d38:	lea    0x110(%rsp),%rbx
   29d40:	mov    0x5c139(%rip),%r12        # 85e80 <_DYNAMIC+0x558>
   29d47:	mov    %r15,0xb0(%rsp)
   29d4f:	mov    %rax,%rdx
   29d52:	inc    %rax
   29d55:	mov    %rax,0xf0(%rsp)
   29d5d:	mov    %rdx,0xe8(%rsp)
   29d65:	mov    %rdx,0x58(%rsp)
   29d6a:	movq   $0x0,0x18(%rsp)
   29d73:	call   *%rcx
   29d75:	mov    %rax,0xc0(%rsp)
   29d7d:	mov    %edx,0xc8(%rsp)
   29d84:	xor    %r9d,%r9d
   29d87:	mov    0x8(%rsp),%rdx
   29d8c:	jmp    29da5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f5>
   29d8e:	xchg   %ax,%ax
   29d90:	add    $0x30,%rdx
   29d94:	inc    %r9
   29d97:	mov    %rax,0x18(%rsp)
   29d9c:	cmp    %r15,%rdx
   29d9f:	je     2a1ea <oms_cli::bench::run_split::<oms_cli::write_out>+0x73a>
   29da5:	mov    %r9,0x10(%rsp)
   29daa:	mov    %r13,%rdi
   29dad:	mov    %rbx,%rsi
   29db0:	mov    %rdx,0x28(%rsp)
   29db5:	call   *%r12
   29db8:	cmpb   $0x0,0x60(%rsp)
   29dbd:	je     29df0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x340>
   29dbf:	movzbl 0x61(%rsp),%r10d
   29dc5:	mov    $0xd00,%esi
   29dca:	xor    %r11d,%r11d
   29dcd:	xor    %eax,%eax
   29dcf:	xor    %ecx,%ecx
   29dd1:	xor    %edi,%edi
   29dd3:	mov    0x10(%rsp),%r9
   29dd8:	mov    0x28(%rsp),%rdx
   29ddd:	jmp    2a06e <oms_cli::bench::run_split::<oms_cli::write_out>+0x5be>
   29de2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
   29df0:	mov    0x88(%rsp),%r10
   29df8:	lea    0x1(%r10),%r11
   29dfc:	cmp    $0x1000,%r11
   29e03:	ja     2a2fe <oms_cli::bench::run_split::<oms_cli::write_out>+0x84e>
   29e09:	mov    %r15,%r8
   29e0c:	mov    0x68(%rsp),%r15
   29e11:	test   %r10,%r10
   29e14:	je     29e4d <oms_cli::bench::run_split::<oms_cli::write_out>+0x39d>
   29e16:	mov    0x78(%rsp),%rdx
   29e1b:	mov    0x80(%rsp),%rbx
   29e23:	mov    %r10d,%r14d
   29e26:	and    $0x3,%r14d
   29e2a:	cmp    $0x4,%r10
   29e2e:	mov    %rdx,0x100(%rsp)
   29e36:	jae    29e80 <oms_cli::bench::run_split::<oms_cli::write_out>+0x3d0>
   29e38:	xor    %r12d,%r12d
   29e3b:	mov    %r10,%rcx
   29e3e:	mov    0x10(%rsp),%r9
   29e43:	mov    0x28(%rsp),%rdx
   29e48:	jmp    29fe9 <oms_cli::bench::run_split::<oms_cli::write_out>+0x539>
   29e4d:	mov    %r15,0x188(%rsp)
   29e55:	mov    0x28(%rsp),%rdx
   29e5a:	mov    0x20(%rdx),%rax
   29e5e:	mov    $0xd02,%esi
   29e63:	mov    $0x1,%cl
   29e65:	mov    $0x1,%r11d
   29e6b:	mov    $0x1,%r10d
   29e71:	mov    $0x1,%edi
   29e76:	mov    0x10(%rsp),%r9
   29e7b:	jmp    2a06b <oms_cli::bench::run_split::<oms_cli::write_out>+0x5bb>
   29e80:	mov    %r14,0xf8(%rsp)
   29e88:	mov    %r10,%rax
   29e8b:	and    $0xfffffffffffffffc,%rax
   29e8f:	mov    %rax,0x108(%rsp)
   29e97:	mov    %rdx,%rax
   29e9a:	neg    %rax
   29e9d:	mov    %r10,%rcx
   29ea0:	add    $0xfffffffffffffffd,%r10
   29ea4:	imul   %rax,%r10
   29ea8:	lea    0x0(,%rdx,4),%r11
   29eb0:	lea    -0x2(%rcx),%r14
   29eb4:	imul   %rax,%r14
   29eb8:	lea    -0x1(%rcx),%rbp
   29ebc:	imul   %rax,%rbp
   29ec0:	mov    %rcx,0xb8(%rsp)
   29ec8:	imul   %rdx,%rcx
   29ecc:	neg    %rcx
   29ecf:	xor    %r12d,%r12d
   29ed2:	jmp    29f15 <oms_cli::bench::run_split::<oms_cli::write_out>+0x465>
   29ed4:	data16 data16 cs nopw 0x0(%rax,%rax,1)
   29ee0:	mov    %r15,%rax
   29ee3:	sub    %rsi,%r13
   29ee6:	sub    %rdx,%r13
   29ee9:	mov    %r15,0x1a0(%rsp,%r12,8)
   29ef1:	mov    %r13,%r15
   29ef4:	sub    %rax,%r15
   29ef7:	add    $0x4,%r12
   29efb:	add    %r11,%r10
   29efe:	add    %r11,%r14
   29f01:	add    %r11,%rbp
   29f04:	add    %r11,%rcx
   29f07:	cmp    %r12,0x108(%rsp)
   29f0f:	je     29fa5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4f5>
   29f15:	lea    (%r15,%rcx,1),%rdi
   29f19:	cmp    %rbx,%rdi
   29f1c:	jb     29f21 <oms_cli::bench::run_split::<oms_cli::write_out>+0x471>
   29f1e:	mov    %rbx,%rdi
   29f21:	mov    %rdi,0x188(%rsp,%r12,8)
   29f29:	mov    %r15,%r13
   29f2c:	sub    %rdi,%r13
   29f2f:	mov    %rbp,%rsi
   29f32:	add    %r13,%rsi
   29f35:	cmp    %rbx,%rsi
   29f38:	jb     29f3d <oms_cli::bench::run_split::<oms_cli::write_out>+0x48d>
   29f3a:	mov    %rbx,%rsi
   29f3d:	mov    %rsi,0x190(%rsp,%r12,8)
   29f45:	lea    (%r15,%rbp,1),%r8
   29f49:	sub    %rdi,%r8
   29f4c:	mov    %rbx,%rax
   29f4f:	cmp    %r8,%rbx
   29f52:	jb     29f57 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4a7>
   29f54:	mov    %r8,%rax
   29f57:	mov    %r15,%rdx
   29f5a:	sub    %rax,%rdx
   29f5d:	sub    %rdi,%rdx
   29f60:	add    %r14,%rdx
   29f63:	cmp    %rbx,%rdx
   29f66:	jb     29f6b <oms_cli::bench::run_split::<oms_cli::write_out>+0x4bb>
   29f68:	mov    %rbx,%rdx
   29f6b:	mov    %rdx,0x198(%rsp,%r12,8)
   29f73:	lea    (%r15,%r14,1),%r8
   29f77:	sub    %rax,%r8
   29f7a:	sub    %rdi,%r8
   29f7d:	mov    %rbx,%r9
   29f80:	cmp    %r8,%rbx
   29f83:	jb     29f88 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4d8>
   29f85:	mov    %r8,%r9
   29f88:	sub    %r9,%r15
   29f8b:	sub    %rax,%r15
   29f8e:	sub    %rdi,%r15
   29f91:	add    %r10,%r15
   29f94:	cmp    %rbx,%r15
   29f97:	jb     29ee0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x430>
   29f9d:	mov    %rbx,%r15
   29fa0:	jmp    29ee0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x430>
   29fa5:	mov    0xf8(%rsp),%r14
   29fad:	test   %r14,%r14
   29fb0:	mov    0x28(%rsp),%rdx
   29fb5:	je     2a1bd <oms_cli::bench::run_split::<oms_cli::write_out>+0x70d>
   29fbb:	mov    0xb8(%rsp),%r10
   29fc3:	mov    %r10,%rcx
   29fc6:	sub    %r12,%rcx
   29fc9:	mov    0xb0(%rsp),%r8
   29fd1:	movabs $0x9e3779b97f4a7c15,%rbp
   29fdb:	lea    0x60(%rsp),%r13
   29fe0:	mov    0x10(%rsp),%r9
   29fe5:	lea    0x1(%r10),%r11
   29fe9:	lea    (%rsp,%r12,8),%rax
   29fed:	add    $0x188,%rax
   29ff3:	mov    0x100(%rsp),%r12
   29ffb:	imul   %r12,%rcx
   29fff:	neg    %rcx
   2a002:	xor    %esi,%esi
   2a004:	data16 data16 cs nopw 0x0(%rax,%rax,1)
   2a010:	lea    (%r15,%rcx,1),%rdi
   2a014:	cmp    %rbx,%rdi
   2a017:	cmovae %rbx,%rdi
   2a01b:	mov    %rdi,(%rax,%rsi,8)
   2a01f:	sub    %rdi,%r15
   2a022:	inc    %rsi
   2a025:	add    %r12,%rcx
   2a028:	cmp    %rsi,%r14
   2a02b:	jne    2a010 <oms_cli::bench::run_split::<oms_cli::write_out>+0x560>
   2a02d:	mov    %r15,0x188(%rsp,%r10,8)
   2a035:	mov    0x20(%rdx),%rax
   2a039:	mov    $0x1,%edi
   2a03e:	test   %r11,%r11
   2a041:	mov    0x5be38(%rip),%r12        # 85e80 <_DYNAMIC+0x558>
   2a048:	je     2a056 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5a6>
   2a04a:	mov    $0xd02,%esi
   2a04f:	mov    $0x1,%cl
   2a051:	mov    %r11,%r10
   2a054:	jmp    2a063 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5b3>
   2a056:	mov    $0xd00,%esi
   2a05b:	xor    %r11d,%r11d
   2a05e:	xor    %r10d,%r10d
   2a061:	xor    %ecx,%ecx
   2a063:	lea    0x110(%rsp),%rbx
   2a06b:	mov    %r8,%r15
   2a06e:	mov    0x18(%rsp),%r8
   2a073:	add    %r9,%r8
   2a076:	imul   %rbp,%r8
   2a07a:	rorx   $0x25,%r8,%r8
   2a080:	add    %rsi,%r8
   2a083:	imul   %rbp,%r8
   2a087:	rorx   $0x25,%r8,%rsi
   2a08d:	add    %rdi,%rsi
   2a090:	imul   %rbp,%rsi
   2a094:	rorx   $0x25,%rsi,%rsi
   2a09a:	add    %r10,%rsi
   2a09d:	imul   %rbp,%rsi
   2a0a1:	rorx   $0x25,%rsi,%rsi
   2a0a7:	add    %rax,%rsi
   2a0aa:	imul   %rbp,%rsi
   2a0ae:	rorx   $0x25,%rsi,%rax
   2a0b4:	imul   %rbp,%rax
   2a0b8:	rorx   $0x25,%rax,%rax
   2a0be:	test   %cl,%cl
   2a0c0:	je     29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a0c6:	test   %r11,%r11
   2a0c9:	je     29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a0cf:	lea    0x0(,%r11,8),%rdi
   2a0d7:	add    $0xfffffffffffffff8,%rdi
   2a0db:	mov    %edi,%esi
   2a0dd:	shr    $0x3,%esi
   2a0e0:	inc    %esi
   2a0e2:	and    $0x7,%esi
   2a0e5:	je     2a123 <oms_cli::bench::run_split::<oms_cli::write_out>+0x673>
   2a0e7:	shl    $0x3,%esi
   2a0ea:	lea    0x188(%rsp),%rcx
   2a0f2:	data16 data16 data16 data16 cs nopw 0x0(%rax,%rax,1)
   2a100:	add    (%rcx),%rax
   2a103:	add    $0x8,%rcx
   2a107:	imul   %rbp,%rax
   2a10b:	rorx   $0x25,%rax,%rax
   2a111:	add    $0xfffffffffffffff8,%rsi
   2a115:	jne    2a100 <oms_cli::bench::run_split::<oms_cli::write_out>+0x650>
   2a117:	cmp    $0x38,%rdi
   2a11b:	jb     29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a121:	jmp    2a135 <oms_cli::bench::run_split::<oms_cli::write_out>+0x685>
   2a123:	lea    0x188(%rsp),%rcx
   2a12b:	cmp    $0x38,%rdi
   2a12f:	jb     29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a135:	lea    (%rsp,%r11,8),%rsi
   2a139:	add    $0x188,%rsi
   2a140:	add    (%rcx),%rax
   2a143:	imul   %rbp,%rax
   2a147:	rorx   $0x25,%rax,%rax
   2a14d:	add    0x8(%rcx),%rax
   2a151:	imul   %rbp,%rax
   2a155:	rorx   $0x25,%rax,%rax
   2a15b:	add    0x10(%rcx),%rax
   2a15f:	imul   %rbp,%rax
   2a163:	rorx   $0x25,%rax,%rax
   2a169:	add    0x18(%rcx),%rax
   2a16d:	imul   %rbp,%rax
   2a171:	rorx   $0x25,%rax,%rax
   2a177:	add    0x20(%rcx),%rax
   2a17b:	imul   %rbp,%rax
   2a17f:	rorx   $0x25,%rax,%rax
   2a185:	add    0x28(%rcx),%rax
   2a189:	imul   %rbp,%rax
   2a18d:	rorx   $0x25,%rax,%rax
   2a193:	add    0x30(%rcx),%rax
   2a197:	imul   %rbp,%rax
   2a19b:	rorx   $0x25,%rax,%rax
   2a1a1:	add    0x38(%rcx),%rax
   2a1a5:	add    $0x40,%rcx
   2a1a9:	imul   %rbp,%rax
   2a1ad:	rorx   $0x25,%rax,%rax
   2a1b3:	cmp    %rsi,%rcx
   2a1b6:	jne    2a140 <oms_cli::bench::run_split::<oms_cli::write_out>+0x690>
   2a1b8:	jmp    29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a1bd:	mov    0xb0(%rsp),%r8
   2a1c5:	movabs $0x9e3779b97f4a7c15,%rbp
   2a1cf:	lea    0x60(%rsp),%r13
   2a1d4:	mov    0x10(%rsp),%r9
   2a1d9:	mov    0xb8(%rsp),%r10
   2a1e1:	lea    0x1(%r10),%r11
   2a1e5:	jmp    2a02d <oms_cli::bench::run_split::<oms_cli::write_out>+0x57d>
   2a1ea:	lea    0xc0(%rsp),%rdi
   2a1f2:	call   *0x5bc90(%rip)        # 85e88 <_DYNAMIC+0x560>
   2a1f8:	mov    %edx,%ecx
   2a1fa:	mov    %rax,%rdx
   2a1fd:	mov    $0x3b9aca00,%eax
   2a202:	mulx   %rax,%rax,%rdx
   2a207:	mov    %ecx,%ecx
   2a209:	add    %rax,%rcx
   2a20c:	adc    $0x0,%rdx
   2a210:	mov    %rcx,0x30(%rsp)
   2a215:	mov    %rdx,0x38(%rsp)
   2a21a:	lea    0x58(%rsp),%rax
   2a21f:	mov    %rax,0x60(%rsp)
   2a224:	mov    0x5bb6d(%rip),%rax        # 85d98 <_DYNAMIC+0x470>
   2a22b:	mov    %rax,0x68(%rsp)
   2a230:	lea    0x18(%rsp),%rax
   2a235:	mov    %rax,0x70(%rsp)
   2a23a:	mov    0x5ba37(%rip),%rax        # 85c78 <_DYNAMIC+0x350>
   2a241:	mov    %rax,0x78(%rsp)
   2a246:	lea    0x30(%rsp),%rax
   2a24b:	mov    %rax,0x80(%rsp)
   2a253:	mov    0x5bad6(%rip),%rax        # 85d30 <_DYNAMIC+0x408>
   2a25a:	mov    %rax,0x88(%rsp)
   2a262:	lea    0x90(%rsp),%rdi
   2a26a:	lea    -0x24460(%rip),%rsi        # 5e11 <anon.ccccb9d9c5d2aa24a7389c7a482dcaf9.143.llvm.7998865591765960836+0x287>
   2a271:	mov    %r13,%rdx
   2a274:	call   *0x5b8be(%rip)        # 85b38 <_DYNAMIC+0x210>
   2a27a:	mov    0x90(%rsp),%r12
   2a282:	mov    0x98(%rsp),%r13
   2a28a:	mov    0xa0(%rsp),%rdx
   2a292:	lea    0xd0(%rsp),%rdi
   2a29a:	mov    %r13,%rsi
   2a29d:	call   30d00 <oms_cli::write_out>
   2a2a2:	cmpq   $0xffffffffffffffff,0xd0(%rsp)
   2a2ab:	jne    2a483 <oms_cli::bench::run_split::<oms_cli::write_out>+0x9d3>
   2a2b1:	test   %r12,%r12
   2a2b4:	je     2a2bf <oms_cli::bench::run_split::<oms_cli::write_out>+0x80f>
   2a2b6:	mov    %r13,%rdi
   2a2b9:	call   *0x5b8c9(%rip)        # 85b88 <_DYNAMIC+0x260>
   2a2bf:	mov    0xe8(%rsp),%rax
   2a2c7:	cmp    0x50(%rsp),%rax
   2a2cc:	mov    0xf0(%rsp),%rax
   2a2d4:	mov    0x5bb9d(%rip),%rcx        # 85e78 <_DYNAMIC+0x550>
   2a2db:	lea    0x60(%rsp),%r13
   2a2e0:	mov    0x5bb99(%rip),%r12        # 85e80 <_DYNAMIC+0x558>
   2a2e7:	jne    29d4f <oms_cli::bench::run_split::<oms_cli::write_out>+0x29f>
   2a2ed:	mov    0x40(%rsp),%rax
   2a2f2:	movq   $0xffffffffffffffff,(%rax)
   2a2f9:	jmp    2a4af <oms_cli::bench::run_split::<oms_cli::write_out>+0x9ff>
   2a2fe:	movb   $0x1d,0x30(%rsp)
   2a303:	lea    0x30(%rsp),%rax
   2a308:	mov    %rax,0xd0(%rsp)
   2a310:	lea    0xbfa9(%rip),%rax        # 362c0 <<oms_core::types::DenyReason as core::fmt::Debug>::fmt>
   2a317:	mov    %rax,0xd8(%rsp)
   2a31f:	lea    -0x25285(%rip),%rsi        # 50a1 <anon.b73d686095d6ff76eca06c7da792cfe3.102.llvm.4198764712896087587+0x4c>
   2a326:	lea    0x90(%rsp),%rdi
   2a32e:	lea    0xd0(%rsp),%rdx
   2a336:	call   *0x5b7fc(%rip)        # 85b38 <_DYNAMIC+0x210>
   2a33c:	mov    0xa0(%rsp),%rax
   2a344:	vmovaps 0x90(%rsp),%xmm0
   2a34d:	mov    0x40(%rsp),%rcx
   2a352:	vmovups %xmm0,(%rcx)
   2a356:	mov    %rax,0x10(%rcx)
   2a35a:	jmp    2a4af <oms_cli::bench::run_split::<oms_cli::write_out>+0x9ff>
   2a35f:	incq   0x50(%rsp)
   2a364:	xor    %r14d,%r14d
   2a367:	lea    0x60(%rsp),%rbp
   2a36c:	mov    0x5b7c5(%rip),%r15        # 85b38 <_DYNAMIC+0x210>
   2a373:	lea    0xd0(%rsp),%rbx
   2a37b:	jmp    2a38e <oms_cli::bench::run_split::<oms_cli::write_out>+0x8de>
   2a37d:	nopl   (%rax)
   2a380:	inc    %r14
   2a383:	cmp    %r14,0x50(%rsp)
   2a388:	je     2a2ed <oms_cli::bench::run_split::<oms_cli::write_out>+0x83d>
   2a38e:	mov    %r14,0x58(%rsp)
   2a393:	movq   $0x0,0x18(%rsp)
   2a39c:	call   *0x5bad6(%rip)        # 85e78 <_DYNAMIC+0x550>
   2a3a2:	mov    %rax,0xc0(%rsp)
   2a3aa:	mov    %edx,0xc8(%rsp)
   2a3b1:	lea    0xc0(%rsp),%rdi
   2a3b9:	call   *0x5bac9(%rip)        # 85e88 <_DYNAMIC+0x560>
   2a3bf:	mov    %edx,%ecx
   2a3c1:	mov    %rax,%rdx
   2a3c4:	mov    $0x3b9aca00,%eax
   2a3c9:	mulx   %rax,%rax,%rdx
   2a3ce:	mov    %ecx,%ecx
   2a3d0:	add    %rax,%rcx
   2a3d3:	adc    $0x0,%rdx
   2a3d7:	mov    %rcx,0x30(%rsp)
   2a3dc:	mov    %rdx,0x38(%rsp)
   2a3e1:	lea    0x58(%rsp),%rax
   2a3e6:	mov    %rax,0x60(%rsp)
   2a3eb:	mov    0x5b9a6(%rip),%rax        # 85d98 <_DYNAMIC+0x470>
   2a3f2:	mov    %rax,0x68(%rsp)
   2a3f7:	lea    0x18(%rsp),%rax
   2a3fc:	mov    %rax,0x70(%rsp)
   2a401:	mov    0x5b870(%rip),%rax        # 85c78 <_DYNAMIC+0x350>
   2a408:	mov    %rax,0x78(%rsp)
   2a40d:	lea    0x30(%rsp),%rax
   2a412:	mov    %rax,0x80(%rsp)
   2a41a:	mov    0x5b90f(%rip),%rax        # 85d30 <_DYNAMIC+0x408>
   2a421:	mov    %rax,0x88(%rsp)
   2a429:	lea    0x90(%rsp),%rdi
   2a431:	lea    -0x24627(%rip),%rsi        # 5e11 <anon.ccccb9d9c5d2aa24a7389c7a482dcaf9.143.llvm.7998865591765960836+0x287>
   2a438:	mov    %rbp,%rdx
   2a43b:	call   *%r15
   2a43e:	mov    0x90(%rsp),%r12
   2a446:	mov    0x98(%rsp),%r13
   2a44e:	mov    0xa0(%rsp),%rdx
   2a456:	mov    %rbx,%rdi
   2a459:	mov    %r13,%rsi
   2a45c:	call   30d00 <oms_cli::write_out>
   2a461:	cmpq   $0xffffffffffffffff,0xd0(%rsp)
   2a46a:	jne    2a483 <oms_cli::bench::run_split::<oms_cli::write_out>+0x9d3>
   2a46c:	test   %r12,%r12
   2a46f:	je     2a380 <oms_cli::bench::run_split::<oms_cli::write_out>+0x8d0>
   2a475:	mov    %r13,%rdi
   2a478:	call   *0x5b70a(%rip)        # 85b88 <_DYNAMIC+0x260>
   2a47e:	jmp    2a380 <oms_cli::bench::run_split::<oms_cli::write_out>+0x8d0>
   2a483:	mov    0xe0(%rsp),%rax
   2a48b:	mov    0x40(%rsp),%rcx
   2a490:	mov    %rax,0x10(%rcx)
   2a494:	vmovups 0xd0(%rsp),%xmm0
   2a49d:	vmovups %xmm0,(%rcx)
   2a4a1:	test   %r12,%r12
   2a4a4:	je     2a4af <oms_cli::bench::run_split::<oms_cli::write_out>+0x9ff>
   2a4a6:	mov    %r13,%rdi
   2a4a9:	call   *0x5b6d9(%rip)        # 85b88 <_DYNAMIC+0x260>
   2a4af:	cmpq   $0x0,0x20(%rsp)
   2a4b5:	je     2a4c2 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa12>
   2a4b7:	mov    0x8(%rsp),%rdi
   2a4bc:	call   *0x5b6c6(%rip)        # 85b88 <_DYNAMIC+0x260>
   2a4c2:	cmpq   $0x0,0xa8(%rsp)
   2a4cb:	je     2a4d8 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa28>
   2a4cd:	mov    0x48(%rsp),%rdi
   2a4d2:	call   *0x5b6b0(%rip)        # 85b88 <_DYNAMIC+0x260>
   2a4d8:	add    $0x8188,%rsp
   2a4df:	pop    %rbx
   2a4e0:	pop    %r12
   2a4e2:	pop    %r13
   2a4e4:	pop    %r14
   2a4e6:	pop    %r15
   2a4e8:	pop    %rbp
   2a4e9:	vzeroupper
   2a4ec:	ret
   2a4ed:	lea    0x59df4(%rip),%rdi        # 842e8 <anon.455f06695d1778ce4868fb868d4ee402.1812.llvm.12776198589576859562+0x4f0>
   2a4f4:	call   *0x5b786(%rip)        # 85c80 <_DYNAMIC+0x358>
   2a4fa:	mov    $0x1,%edi
   2a4ff:	mov    $0x25,%esi
   2a504:	call   *0x5b5a6(%rip)        # 85ab0 <_DYNAMIC+0x188>
   2a50a:	mov    $0x8,%edi
   2a50f:	mov    %r15,%rsi
   2a512:	call   *0x5b598(%rip)        # 85ab0 <_DYNAMIC+0x188>
   2a518:	int3
   2a519:	int3
   2a51a:	int3
   2a51b:	int3
   2a51c:	int3
   2a51d:	int3
   2a51e:	int3
   2a51f:	int3
