0000000000029bb0 <oms_cli::bench::run_split::<oms_cli::write_out>>:
   29bb0:      	pushq	%rbp
   29bb1:      	pushq	%r15
   29bb3:      	pushq	%r14
   29bb5:      	pushq	%r13
   29bb7:      	pushq	%r12
   29bb9:      	pushq	%rbx
   29bba:      	movq	%rsp, %r11
   29bbd:      	subq	$0x8000, %r11           # imm = 0x8000
   29bc4:      	subq	$0x1000, %rsp           # imm = 0x1000
   29bcb:      	movq	$0x0, (%rsp)
   29bd3:      	cmpq	%r11, %rsp
   29bd6:      	jne	0x29bc4 <oms_cli::bench::run_split::<oms_cli::write_out>+0x14>
   29bd8:      	subq	$0x178, %rsp            # imm = 0x178
   29bdf:      	movq	%rdi, %r12
   29be2:      	movq	%rcx, 0x40(%rsp)
   29be7:      	leaq	-0x1(%rcx), %rax
   29beb:      	cmpq	$0x2710, %rax           # imm = 0x2710
   29bf1:      	jae	0x29c6c <oms_cli::bench::run_split::<oms_cli::write_out>+0xbc>
   29bf3:      	leaq	0x178(%rsp), %rdi
   29bfb:      	callq	0x35680 <oms_cli::protocol::load_stream>
   29c00:      	movq	0x178(%rsp), %r15
   29c08:      	movq	0x180(%rsp), %r14
   29c10:      	movq	0x188(%rsp), %r13
   29c18:      	cmpq	$-0x1, %r15
   29c1c:      	je	0x29cb5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x105>
   29c22:      	movl	0x1a4(%rsp), %esi
   29c29:      	leaq	0x178(%rsp), %rdi
   29c31:      	movq	%r14, %rdx
   29c34:      	movq	%r13, %rcx
   29c37:      	callq	0x320e0 <oms_cli::bench::validate_split>
   29c3c:      	cmpq	$-0x1, 0x178(%rsp)
   29c45:      	je	0x29cd0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x120>
   29c4b:      	movq	0x188(%rsp), %rax
   29c53:      	movq	%rax, 0x10(%r12)
   29c58:      	vmovups	0x178(%rsp), %xmm0
   29c61:      	vmovups	%xmm0, (%r12)
   29c67:      	jmp	0x2a5dd <oms_cli::bench::run_split::<oms_cli::write_out>+0xa2d>
   29c6c:      	movl	$0x25, %edi
   29c71:      	callq	*0x5bfc9(%rip)          # 0x85c40 <gettid+0x85c40>
   29c77:      	testq	%rax, %rax
   29c7a:      	je	0x2a636 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa86>
   29c80:      	vmovups	-0x200e8(%rip), %ymm0   # 0x9ba0 <anon.455f06695d1778ce4868fb868d4ee402.1546.llvm.12776198589576859562+0x500>
   29c88:      	vmovups	%ymm0, (%rax)
   29c8c:      	movabsq	$0x30303030313d2e2e, %rcx # imm = 0x30303030313D2E2E
   29c96:      	movq	%rcx, 0x1d(%rax)
   29c9a:      	movq	$0x25, (%r12)
   29ca2:      	movq	%rax, 0x8(%r12)
   29ca7:      	movq	$0x25, 0x10(%r12)
   29cb0:      	jmp	0x2a5eb <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3b>
   29cb5:      	movq	0x190(%rsp), %rax
   29cbd:      	movq	%r14, (%r12)
   29cc1:      	movq	%r13, 0x8(%r12)
   29cc6:      	movq	%rax, 0x10(%r12)
   29ccb:      	jmp	0x2a5eb <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3b>
   29cd0:      	movq	%r13, %rax
   29cd3:      	shlq	$0x4, %rax
   29cd7:      	leaq	(%rax,%rax,2), %rdi
   29cdb:      	testq	%r13, %r13
   29cde:      	je	0x29d8c <oms_cli::bench::run_split::<oms_cli::write_out>+0x1dc>
   29ce4:      	movq	%rdi, %rbp
   29ce7:      	callq	*0x5bf53(%rip)          # 0x85c40 <gettid+0x85c40>
   29ced:      	testq	%rax, %rax
   29cf0:      	je	0x2a646 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa96>
   29cf6:      	movq	%rax, (%rsp)
   29cfa:      	addq	$0x2a, %rax
   29cfe:      	leaq	0x3d(%r14), %rcx
   29d02:      	movq	%r13, %rdx
   29d05:      	nopw	%cs:(%rax,%rax)
   29d10:      	cmpb	$0x1, -0x4(%rcx)
   29d14:      	ja	0x2a617 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa67>
   29d1a:      	movzbl	-0x3(%rcx), %esi
   29d1e:      	cmpw	$0x1, %si
   29d22:      	ja	0x2a617 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa67>
   29d28:      	movzbl	-0x2(%rcx), %edi
   29d2c:      	cmpw	$0x3, %di
   29d30:      	jae	0x2a617 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa67>
   29d36:      	movzwl	%di, %edi
   29d39:      	shll	$0x8, %edi
   29d3c:      	movzwl	%si, %esi
   29d3f:      	orl	%edi, %esi
   29d41:      	movzbl	(%rcx), %edi
   29d44:      	movq	-0x35(%rcx), %r8
   29d48:      	movq	-0x25(%rcx), %r9
   29d4c:      	xorl	%r10d, %r10d
   29d4f:      	testq	%r9, %r9
   29d52:      	setne	%r10b
   29d56:      	movq	-0x1d(%rcx), %r11
   29d5a:      	xorl	%ebx, %ebx
   29d5c:      	testq	%r11, %r11
   29d5f:      	setne	%bl
   29d62:      	movq	%r10, -0x2a(%rax)
   29d66:      	movq	%r9, -0x22(%rax)
   29d6a:      	movq	%rbx, -0x1a(%rax)
   29d6e:      	movq	%r11, -0x12(%rax)
   29d72:      	movq	%r8, -0xa(%rax)
   29d76:      	movw	%si, -0x2(%rax)
   29d7a:      	movb	%dil, (%rax)
   29d7d:      	addq	$0x30, %rax
   29d81:      	addq	$0x40, %rcx
   29d85:      	decq	%rdx
   29d88:      	jne	0x29d10 <oms_cli::bench::run_split::<oms_cli::write_out>+0x160>
   29d8a:      	jmp	0x29d98 <oms_cli::bench::run_split::<oms_cli::write_out>+0x1e8>
   29d8c:      	movq	%rdi, %rbp
   29d8f:      	movl	$0x8, %eax
   29d94:      	movq	%rax, (%rsp)
   29d98:      	movq	%r12, 0x28(%rsp)
   29d9d:      	movq	%r15, 0x30(%rsp)
   29da2:      	movq	%r14, 0x38(%rsp)
   29da7:      	movb	$0x0, 0x16a(%rsp)
   29daf:      	movq	$0x1, 0x160(%rsp)
   29dbb:      	movw	$0x200, 0x168(%rsp)     # imm = 0x200
   29dc5:      	vmovaps	-0x2076d(%rip), %ymm0   # 0x9660 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x350>
   29dcd:      	vmovups	%ymm0, 0x140(%rsp)
   29dd6:      	vmovaps	-0x207de(%rip), %ymm0   # 0x9600 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x2f0>
   29dde:      	vmovups	%ymm0, 0x100(%rsp)
   29de7:      	vmovaps	-0x2084f(%rip), %ymm0   # 0x95a0 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x290>
   29def:      	vmovups	%ymm0, 0x120(%rsp)
   29df8:      	leaq	0x178(%rsp), %rdi
   29e00:      	movl	$0x8000, %edx           # imm = 0x8000
   29e05:      	xorl	%esi, %esi
   29e07:      	vzeroupper
   29e0a:      	callq	*0x5be60(%rip)          # 0x85c70 <gettid+0x85c70>
   29e10:      	movq	%r13, 0x20(%rsp)
   29e15:      	testq	%r13, %r13
   29e18:      	je	0x2a46e <oms_cli::bench::run_split::<oms_cli::write_out>+0x8be>
   29e1e:      	addq	(%rsp), %rbp
   29e22:      	movabsq	$-0x61c8864680b583eb, %r13 # imm = 0x9E3779B97F4A7C15
   29e2c:      	xorl	%eax, %eax
   29e2e:      	movq	0x5c1e3(%rip), %rcx     # 0x86018 <gettid+0x86018>
   29e35:      	leaq	0x80(%rsp), %r14
   29e3d:      	leaq	0x100(%rsp), %rbx
   29e45:      	movq	0x5c1d4(%rip), %r15     # 0x86020 <gettid+0x86020>
   29e4c:      	movq	%rbp, 0xf0(%rsp)
   29e54:      	movq	%rax, %rdx
   29e57:      	incq	%rax
   29e5a:      	movq	%rax, 0xe8(%rsp)
   29e62:      	movq	%rdx, 0xe0(%rsp)
   29e6a:      	movq	%rdx, 0x58(%rsp)
   29e6f:      	movq	$0x0, 0x8(%rsp)
   29e78:      	callq	*%rcx
   29e7a:      	movq	%rax, 0xb8(%rsp)
   29e82:      	movl	%edx, 0xc0(%rsp)
   29e89:      	xorl	%r12d, %r12d
   29e8c:      	movq	(%rsp), %r9
   29e90:      	jmp	0x29eb5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x305>
   29e92:      	nopw	%cs:(%rax,%rax)
   29ea0:      	addq	$0x30, %r9
   29ea4:      	incq	%r12
   29ea7:      	movq	%rcx, 0x8(%rsp)
   29eac:      	cmpq	%rbp, %r9
   29eaf:      	je	0x2a2cd <oms_cli::bench::run_split::<oms_cli::write_out>+0x71d>
   29eb5:      	movq	%r14, %rdi
   29eb8:      	movq	%rbx, %rsi
   29ebb:      	movq	%r9, 0x48(%rsp)
   29ec0:      	movq	%r9, %rdx
   29ec3:      	callq	*%r15
   29ec6:      	cmpb	$0x0, 0x80(%rsp)
   29ece:      	je	0x29ef0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x340>
   29ed0:      	movzbl	0x81(%rsp), %esi
   29ed8:      	movl	$0xd00, %edi            # imm = 0xD00
   29edd:      	xorl	%r10d, %r10d
   29ee0:      	xorl	%ecx, %ecx
   29ee2:      	xorl	%edx, %edx
   29ee4:      	xorl	%eax, %eax
   29ee6:      	movq	0x48(%rsp), %r9
   29eeb:      	jmp	0x2a186 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5d6>
   29ef0:      	movq	0xa8(%rsp), %rcx
   29ef8:      	leaq	0x1(%rcx), %rax
   29efc:      	cmpq	$0x1000, %rax           # imm = 0x1000
   29f02:      	ja	0x2a407 <oms_cli::bench::run_split::<oms_cli::write_out>+0x857>
   29f08:      	movq	0x88(%rsp), %rsi
   29f10:      	testq	%rcx, %rcx
   29f13:      	je	0x2a0ca <oms_cli::bench::run_split::<oms_cli::write_out>+0x51a>
   29f19:      	movq	%rax, 0xf8(%rsp)
   29f21:      	movq	%r12, 0xb0(%rsp)
   29f29:      	movq	0x98(%rsp), %rdx
   29f31:      	movq	0xa0(%rsp), %r14
   29f39:      	movq	%rcx, %r9
   29f3c:      	negq	%r9
   29f3f:      	movq	%rdx, %rax
   29f42:      	negq	%rax
   29f45:      	leaq	-0x3(%rcx), %r10
   29f49:      	imulq	%rax, %r10
   29f4d:      	leaq	-0x2(%rcx), %r11
   29f51:      	imulq	%rax, %r11
   29f55:      	decq	%rcx
   29f58:      	imulq	%rax, %rcx
   29f5c:      	movq	%r9, 0x50(%rsp)
   29f61:      	imulq	%rdx, %r9
   29f65:      	shlq	$0x2, %rdx
   29f69:      	movl	$0x3, %edi
   29f6e:      	xorl	%eax, %eax
   29f70:      	jmp	0x29fb9 <oms_cli::bench::run_split::<oms_cli::write_out>+0x409>
   29f72:      	nopw	%cs:(%rax,%rax)
   29f80:      	movq	%rsi, 0x178(%rsp,%rdi,8)
   29f88:      	subq	%rsi, %r12
   29f8b:      	leaq	0x4(%r8), %rax
   29f8f:      	movq	0x50(%rsp), %rsi
   29f94:      	leaq	(%rsi,%rdi), %rbx
   29f98:      	addq	$0x4, %rbx
   29f9c:      	addq	$0x4, %rdi
   29fa0:      	addq	%rdx, %r10
   29fa3:      	addq	%rdx, %r11
   29fa6:      	addq	%rdx, %rcx
   29fa9:      	addq	%rdx, %r9
   29fac:      	movq	%r12, %rsi
   29faf:      	cmpq	$0x3, %rbx
   29fb3:      	je	0x2a10f <oms_cli::bench::run_split::<oms_cli::write_out>+0x55f>
   29fb9:      	cmpq	$0x1003, %rdi           # imm = 0x1003
   29fc0:      	je	0x2a600 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa50>
   29fc6:      	movq	%rax, %r8
   29fc9:      	leaq	(%r9,%rsi), %rax
   29fcd:      	cmpq	%r14, %rax
   29fd0:      	jb	0x29fd5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x425>
   29fd2:      	movq	%r14, %rax
   29fd5:      	movq	%rax, 0x160(%rsp,%rdi,8)
   29fdd:      	movq	%rsi, %r12
   29fe0:      	subq	%rax, %r12
   29fe3:      	movq	0x50(%rsp), %rax
   29fe8:      	addq	%rdi, %rax
   29feb:      	cmpq	$0x2, %rax
   29fef:      	je	0x2a0f7 <oms_cli::bench::run_split::<oms_cli::write_out>+0x547>
   29ff5:      	leaq	(%r9,%rsi), %rbx
   29ff9:      	movq	%r14, %r15
   29ffc:      	cmpq	%rbx, %r14
   29fff:      	jb	0x2a004 <oms_cli::bench::run_split::<oms_cli::write_out>+0x454>
   2a001:      	movq	%rbx, %r15
   2a004:      	movq	%rsi, %rbx
   2a007:      	subq	%r15, %rbx
   2a00a:      	addq	%rcx, %rbx
   2a00d:      	cmpq	%r14, %rbx
   2a010:      	jb	0x2a015 <oms_cli::bench::run_split::<oms_cli::write_out>+0x465>
   2a012:      	movq	%r14, %rbx
   2a015:      	movq	%rbx, 0x168(%rsp,%rdi,8)
   2a01d:      	subq	%rbx, %r12
   2a020:      	cmpq	$0x1, %rax
   2a024:      	je	0x2a0fd <oms_cli::bench::run_split::<oms_cli::write_out>+0x54d>
   2a02a:      	leaq	(%r9,%rsi), %rax
   2a02e:      	movq	%r14, %rbx
   2a031:      	cmpq	%rax, %r14
   2a034:      	jb	0x2a039 <oms_cli::bench::run_split::<oms_cli::write_out>+0x489>
   2a036:      	movq	%rax, %rbx
   2a039:      	leaq	(%rsi,%rcx), %rax
   2a03d:      	movq	%rax, %r15
   2a040:      	subq	%rbx, %r15
   2a043:      	movq	%r14, %rbp
   2a046:      	cmpq	%r15, %r14
   2a049:      	jb	0x2a04e <oms_cli::bench::run_split::<oms_cli::write_out>+0x49e>
   2a04b:      	movq	%r15, %rbp
   2a04e:      	movq	%rsi, %r15
   2a051:      	subq	%rbp, %r15
   2a054:      	subq	%rbx, %r15
   2a057:      	addq	%r11, %r15
   2a05a:      	cmpq	%r14, %r15
   2a05d:      	jb	0x2a062 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4b2>
   2a05f:      	movq	%r14, %r15
   2a062:      	movq	%r15, 0x170(%rsp,%rdi,8)
   2a06a:      	subq	%r15, %r12
   2a06d:      	movq	0x50(%rsp), %rbx
   2a072:      	addq	%rdi, %rbx
   2a075:      	je	0x2a109 <oms_cli::bench::run_split::<oms_cli::write_out>+0x559>
   2a07b:      	leaq	(%r9,%rsi), %r15
   2a07f:      	movq	%r14, %rbx
   2a082:      	cmpq	%r15, %r14
   2a085:      	jb	0x2a08a <oms_cli::bench::run_split::<oms_cli::write_out>+0x4da>
   2a087:      	movq	%r15, %rbx
   2a08a:      	subq	%rbx, %rax
   2a08d:      	movq	%r14, %r15
   2a090:      	cmpq	%rax, %r14
   2a093:      	jb	0x2a098 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4e8>
   2a095:      	movq	%rax, %r15
   2a098:      	leaq	(%rsi,%r11), %rax
   2a09c:      	subq	%r15, %rax
   2a09f:      	subq	%rbx, %rax
   2a0a2:      	movq	%r14, %rbp
   2a0a5:      	cmpq	%rax, %r14
   2a0a8:      	jb	0x2a0ad <oms_cli::bench::run_split::<oms_cli::write_out>+0x4fd>
   2a0aa:      	movq	%rax, %rbp
   2a0ad:      	subq	%rbp, %rsi
   2a0b0:      	subq	%r15, %rsi
   2a0b3:      	subq	%rbx, %rsi
   2a0b6:      	addq	%r10, %rsi
   2a0b9:      	cmpq	%r14, %rsi
   2a0bc:      	jb	0x29f80 <oms_cli::bench::run_split::<oms_cli::write_out>+0x3d0>
   2a0c2:      	movq	%r14, %rsi
   2a0c5:      	jmp	0x29f80 <oms_cli::bench::run_split::<oms_cli::write_out>+0x3d0>
   2a0ca:      	movq	%rsi, 0x178(%rsp)
   2a0d2:      	movq	0x48(%rsp), %r9
   2a0d7:      	movq	0x20(%r9), %rcx
   2a0db:      	movl	$0xd02, %edi            # imm = 0xD02
   2a0e0:      	movb	$0x1, %dl
   2a0e2:      	movl	$0x1, %r10d
   2a0e8:      	movl	$0x1, %esi
   2a0ed:      	movl	$0x1, %eax
   2a0f2:      	jmp	0x2a186 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5d6>
   2a0f7:      	leaq	0x1(%r8), %rdi
   2a0fb:      	jmp	0x2a117 <oms_cli::bench::run_split::<oms_cli::write_out>+0x567>
   2a0fd:      	movq	%rdi, %r8
   2a100:      	decq	%rdi
   2a103:      	addq	$-0x2, %r8
   2a107:      	jmp	0x2a117 <oms_cli::bench::run_split::<oms_cli::write_out>+0x567>
   2a109:      	leaq	-0x1(%rdi), %r8
   2a10d:      	jmp	0x2a117 <oms_cli::bench::run_split::<oms_cli::write_out>+0x567>
   2a10f:      	orq	$0x3, %r8
   2a113:      	addq	$-0x3, %rdi
   2a117:      	cmpq	$0xfff, %r8             # imm = 0xFFF
   2a11e:      	movq	0xf0(%rsp), %rbp
   2a126:      	leaq	0x80(%rsp), %r14
   2a12e:      	movq	0x48(%rsp), %r9
   2a133:      	movq	0xf8(%rsp), %r10
   2a13b:      	jae	0x2a624 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa74>
   2a141:      	movq	%r12, 0x178(%rsp,%rdi,8)
   2a149:      	movq	0x20(%r9), %rcx
   2a14d:      	movl	$0x1, %eax
   2a152:      	testq	%r10, %r10
   2a155:      	je	0x2a163 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5b3>
   2a157:      	movl	$0xd02, %edi            # imm = 0xD02
   2a15c:      	movb	$0x1, %dl
   2a15e:      	movq	%r10, %rsi
   2a161:      	jmp	0x2a16f <oms_cli::bench::run_split::<oms_cli::write_out>+0x5bf>
   2a163:      	movl	$0xd00, %edi            # imm = 0xD00
   2a168:      	xorl	%r10d, %r10d
   2a16b:      	xorl	%esi, %esi
   2a16d:      	xorl	%edx, %edx
   2a16f:      	leaq	0x100(%rsp), %rbx
   2a177:      	movq	0x5bea2(%rip), %r15     # 0x86020 <gettid+0x86020>
   2a17e:      	movq	0xb0(%rsp), %r12
   2a186:      	movq	0x8(%rsp), %r8
   2a18b:      	addq	%r12, %r8
   2a18e:      	imulq	%r13, %r8
   2a192:      	rorxq	$0x25, %r8, %r8
   2a198:      	addq	%rdi, %r8
   2a19b:      	imulq	%r13, %r8
   2a19f:      	rorxq	$0x25, %r8, %rdi
   2a1a5:      	addq	%rax, %rdi
   2a1a8:      	imulq	%r13, %rdi
   2a1ac:      	rorxq	$0x25, %rdi, %rax
   2a1b2:      	addq	%rsi, %rax
   2a1b5:      	imulq	%r13, %rax
   2a1b9:      	rorxq	$0x25, %rax, %rax
   2a1bf:      	addq	%rcx, %rax
   2a1c2:      	imulq	%r13, %rax
   2a1c6:      	rorxq	$0x25, %rax, %rax
   2a1cc:      	imulq	%r13, %rax
   2a1d0:      	rorxq	$0x25, %rax, %rcx
   2a1d6:      	testb	%dl, %dl
   2a1d8:      	je	0x29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a1de:      	testq	%r10, %r10
   2a1e1:      	je	0x29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a1e7:      	leaq	(,%r10,8), %rsi
   2a1ef:      	addq	$-0x8, %rsi
   2a1f3:      	movl	%esi, %eax
   2a1f5:      	shrl	$0x3, %eax
   2a1f8:      	incl	%eax
   2a1fa:      	andl	$0x7, %eax
   2a1fd:      	je	0x2a233 <oms_cli::bench::run_split::<oms_cli::write_out>+0x683>
   2a1ff:      	shll	$0x3, %eax
   2a202:      	leaq	0x178(%rsp), %rdx
   2a20a:      	nopw	(%rax,%rax)
   2a210:      	addq	(%rdx), %rcx
   2a213:      	addq	$0x8, %rdx
   2a217:      	imulq	%r13, %rcx
   2a21b:      	rorxq	$0x25, %rcx, %rcx
   2a221:      	addq	$-0x8, %rax
   2a225:      	jne	0x2a210 <oms_cli::bench::run_split::<oms_cli::write_out>+0x660>
   2a227:      	cmpq	$0x38, %rsi
   2a22b:      	jb	0x29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a231:      	jmp	0x2a245 <oms_cli::bench::run_split::<oms_cli::write_out>+0x695>
   2a233:      	leaq	0x178(%rsp), %rdx
   2a23b:      	cmpq	$0x38, %rsi
   2a23f:      	jb	0x29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a245:      	leaq	(%rsp,%r10,8), %rax
   2a249:      	addq	$0x178, %rax            # imm = 0x178
   2a24f:      	nop
   2a250:      	addq	(%rdx), %rcx
   2a253:      	imulq	%r13, %rcx
   2a257:      	rorxq	$0x25, %rcx, %rcx
   2a25d:      	addq	0x8(%rdx), %rcx
   2a261:      	imulq	%r13, %rcx
   2a265:      	rorxq	$0x25, %rcx, %rcx
   2a26b:      	addq	0x10(%rdx), %rcx
   2a26f:      	imulq	%r13, %rcx
   2a273:      	rorxq	$0x25, %rcx, %rcx
   2a279:      	addq	0x18(%rdx), %rcx
   2a27d:      	imulq	%r13, %rcx
   2a281:      	rorxq	$0x25, %rcx, %rcx
   2a287:      	addq	0x20(%rdx), %rcx
   2a28b:      	imulq	%r13, %rcx
   2a28f:      	rorxq	$0x25, %rcx, %rcx
   2a295:      	addq	0x28(%rdx), %rcx
   2a299:      	imulq	%r13, %rcx
   2a29d:      	rorxq	$0x25, %rcx, %rcx
   2a2a3:      	addq	0x30(%rdx), %rcx
   2a2a7:      	imulq	%r13, %rcx
   2a2ab:      	rorxq	$0x25, %rcx, %rcx
   2a2b1:      	addq	0x38(%rdx), %rcx
   2a2b5:      	addq	$0x40, %rdx
   2a2b9:      	imulq	%r13, %rcx
   2a2bd:      	rorxq	$0x25, %rcx, %rcx
   2a2c3:      	cmpq	%rax, %rdx
   2a2c6:      	jne	0x2a250 <oms_cli::bench::run_split::<oms_cli::write_out>+0x6a0>
   2a2c8:      	jmp	0x29ea0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f0>
   2a2cd:      	leaq	0xb8(%rsp), %rdi
   2a2d5:      	callq	*0x5bd4d(%rip)          # 0x86028 <gettid+0x86028>
   2a2db:      	movl	%edx, %ecx
   2a2dd:      	movq	%rax, %rdx
   2a2e0:      	movl	$0x3b9aca00, %eax       # imm = 0x3B9ACA00
   2a2e5:      	mulxq	%rax, %rax, %rdx
   2a2ea:      	movl	%ecx, %ecx
   2a2ec:      	addq	%rax, %rcx
   2a2ef:      	adcq	$0x0, %rdx
   2a2f3:      	movq	%rcx, 0x10(%rsp)
   2a2f8:      	movq	%rdx, 0x18(%rsp)
   2a2fd:      	leaq	0x58(%rsp), %rax
   2a302:      	movq	%rax, 0x80(%rsp)
   2a30a:      	movq	0x5bc27(%rip), %rax     # 0x85f38 <gettid+0x85f38>
   2a311:      	movq	%rax, 0x88(%rsp)
   2a319:      	leaq	0x8(%rsp), %rax
   2a31e:      	movq	%rax, 0x90(%rsp)
   2a326:      	movq	0x5baeb(%rip), %rax     # 0x85e18 <gettid+0x85e18>
   2a32d:      	movq	%rax, 0x98(%rsp)
   2a335:      	leaq	0x10(%rsp), %rax
   2a33a:      	movq	%rax, 0xa0(%rsp)
   2a342:      	movq	0x5bb87(%rip), %rax     # 0x85ed0 <gettid+0x85ed0>
   2a349:      	movq	%rax, 0xa8(%rsp)
   2a351:      	leaq	0x60(%rsp), %rdi
   2a356:      	leaq	-0x244cc(%rip), %rsi    # 0x5e91 <anon.ccccb9d9c5d2aa24a7389c7a482dcaf9.143.llvm.7998865591765960836+0x287>
   2a35d:      	movq	%r14, %rdx
   2a360:      	callq	*0x5b9a2(%rip)          # 0x85d08 <gettid+0x85d08>
   2a366:      	movq	0x60(%rsp), %r12
   2a36b:      	movq	0x68(%rsp), %rbx
   2a370:      	movq	0x70(%rsp), %rdx
   2a375:      	leaq	0xc8(%rsp), %rdi
   2a37d:      	movq	%rbx, %rsi
   2a380:      	callq	0x310e0 <oms_cli::write_out>
   2a385:      	cmpq	$-0x1, 0xc8(%rsp)
   2a38e:      	jne	0x2a593 <oms_cli::bench::run_split::<oms_cli::write_out>+0x9e3>
   2a394:      	testq	%r12, %r12
   2a397:      	je	0x2a3a2 <oms_cli::bench::run_split::<oms_cli::write_out>+0x7f2>
   2a399:      	movq	%rbx, %rdi
   2a39c:      	callq	*0x5b8ae(%rip)          # 0x85c50 <gettid+0x85c50>
   2a3a2:      	movq	0xe0(%rsp), %rax
   2a3aa:      	cmpq	0x40(%rsp), %rax
   2a3af:      	movq	0xe8(%rsp), %rax
   2a3b7:      	movq	0x5bc5a(%rip), %rcx     # 0x86018 <gettid+0x86018>
   2a3be:      	leaq	0x100(%rsp), %rbx
   2a3c6:      	movq	0x5bc53(%rip), %r15     # 0x86020 <gettid+0x86020>
   2a3cd:      	jne	0x29e54 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2a4>
   2a3d3:      	movq	0x28(%rsp), %rax
   2a3d8:      	movq	$-0x1, (%rax)
   2a3df:      	cmpq	$0x0, 0x20(%rsp)
   2a3e5:      	je	0x2a3f1 <oms_cli::bench::run_split::<oms_cli::write_out>+0x841>
   2a3e7:      	movq	(%rsp), %rdi
   2a3eb:      	callq	*0x5b85f(%rip)          # 0x85c50 <gettid+0x85c50>
   2a3f1:      	cmpq	$0x0, 0x30(%rsp)
   2a3f7:      	movq	0x38(%rsp), %rdi
   2a3fc:      	jne	0x2a5e5 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa35>
   2a402:      	jmp	0x2a5eb <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3b>
   2a407:      	movb	$0x1d, 0x10(%rsp)
   2a40c:      	leaq	0x10(%rsp), %rax
   2a411:      	movq	%rax, 0xc8(%rsp)
   2a419:      	leaq	0xbc80(%rip), %rax      # 0x360a0 <<oms_core::types::DenyReason as core::fmt::Debug>::fmt>
   2a420:      	movq	%rax, 0xd0(%rsp)
   2a428:      	leaq	-0x2530e(%rip), %rsi    # 0x5121 <anon.b73d686095d6ff76eca06c7da792cfe3.102.llvm.4198764712896087587+0x4c>
   2a42f:      	leaq	0x60(%rsp), %rdi
   2a434:      	leaq	0xc8(%rsp), %rdx
   2a43c:      	callq	*0x5b8c6(%rip)          # 0x85d08 <gettid+0x85d08>
   2a442:      	movq	0x70(%rsp), %rax
   2a447:      	vmovaps	0x60(%rsp), %xmm0
   2a44d:      	movq	0x28(%rsp), %rcx
   2a452:      	vmovups	%xmm0, (%rcx)
   2a456:      	movq	%rax, 0x10(%rcx)
   2a45a:      	movq	0x38(%rsp), %r14
   2a45f:      	movq	0x30(%rsp), %r15
   2a464:      	movq	0x20(%rsp), %r12
   2a469:      	jmp	0x2a5ce <oms_cli::bench::run_split::<oms_cli::write_out>+0xa1e>
   2a46e:      	incq	0x40(%rsp)
   2a473:      	xorl	%r14d, %r14d
   2a476:      	leaq	0x80(%rsp), %rbp
   2a47e:      	movq	0x5b883(%rip), %r15     # 0x85d08 <gettid+0x85d08>
   2a485:      	leaq	0xc8(%rsp), %r13
   2a48d:      	jmp	0x2a49e <oms_cli::bench::run_split::<oms_cli::write_out>+0x8ee>
   2a48f:      	nop
   2a490:      	incq	%r14
   2a493:      	cmpq	%r14, 0x40(%rsp)
   2a498:      	je	0x2a3d3 <oms_cli::bench::run_split::<oms_cli::write_out>+0x823>
   2a49e:      	movq	%r14, 0x58(%rsp)
   2a4a3:      	movq	$0x0, 0x8(%rsp)
   2a4ac:      	callq	*0x5bb66(%rip)          # 0x86018 <gettid+0x86018>
   2a4b2:      	movq	%rax, 0xb8(%rsp)
   2a4ba:      	movl	%edx, 0xc0(%rsp)
   2a4c1:      	leaq	0xb8(%rsp), %rdi
   2a4c9:      	callq	*0x5bb59(%rip)          # 0x86028 <gettid+0x86028>
   2a4cf:      	movl	%edx, %ecx
   2a4d1:      	movq	%rax, %rdx
   2a4d4:      	movl	$0x3b9aca00, %eax       # imm = 0x3B9ACA00
   2a4d9:      	mulxq	%rax, %rax, %rdx
   2a4de:      	movl	%ecx, %ecx
   2a4e0:      	addq	%rax, %rcx
   2a4e3:      	adcq	$0x0, %rdx
   2a4e7:      	movq	%rcx, 0x10(%rsp)
   2a4ec:      	movq	%rdx, 0x18(%rsp)
   2a4f1:      	leaq	0x58(%rsp), %rax
   2a4f6:      	movq	%rax, 0x80(%rsp)
   2a4fe:      	movq	0x5ba33(%rip), %rax     # 0x85f38 <gettid+0x85f38>
   2a505:      	movq	%rax, 0x88(%rsp)
   2a50d:      	leaq	0x8(%rsp), %rax
   2a512:      	movq	%rax, 0x90(%rsp)
   2a51a:      	movq	0x5b8f7(%rip), %rax     # 0x85e18 <gettid+0x85e18>
   2a521:      	movq	%rax, 0x98(%rsp)
   2a529:      	leaq	0x10(%rsp), %rax
   2a52e:      	movq	%rax, 0xa0(%rsp)
   2a536:      	movq	0x5b993(%rip), %rax     # 0x85ed0 <gettid+0x85ed0>
   2a53d:      	movq	%rax, 0xa8(%rsp)
   2a545:      	leaq	0x60(%rsp), %rdi
   2a54a:      	leaq	-0x246c0(%rip), %rsi    # 0x5e91 <anon.ccccb9d9c5d2aa24a7389c7a482dcaf9.143.llvm.7998865591765960836+0x287>
   2a551:      	movq	%rbp, %rdx
   2a554:      	callq	*%r15
   2a557:      	movq	0x60(%rsp), %r12
   2a55c:      	movq	0x68(%rsp), %rbx
   2a561:      	movq	0x70(%rsp), %rdx
   2a566:      	movq	%r13, %rdi
   2a569:      	movq	%rbx, %rsi
   2a56c:      	callq	0x310e0 <oms_cli::write_out>
   2a571:      	cmpq	$-0x1, 0xc8(%rsp)
   2a57a:      	jne	0x2a593 <oms_cli::bench::run_split::<oms_cli::write_out>+0x9e3>
   2a57c:      	testq	%r12, %r12
   2a57f:      	je	0x2a490 <oms_cli::bench::run_split::<oms_cli::write_out>+0x8e0>
   2a585:      	movq	%rbx, %rdi
   2a588:      	callq	*0x5b6c2(%rip)          # 0x85c50 <gettid+0x85c50>
   2a58e:      	jmp	0x2a490 <oms_cli::bench::run_split::<oms_cli::write_out>+0x8e0>
   2a593:      	movq	0xd8(%rsp), %rax
   2a59b:      	movq	0x28(%rsp), %rcx
   2a5a0:      	movq	%rax, 0x10(%rcx)
   2a5a4:      	vmovups	0xc8(%rsp), %xmm0
   2a5ad:      	vmovups	%xmm0, (%rcx)
   2a5b1:      	testq	%r12, %r12
   2a5b4:      	movq	0x38(%rsp), %r14
   2a5b9:      	movq	0x30(%rsp), %r15
   2a5be:      	movq	0x20(%rsp), %r12
   2a5c3:      	je	0x2a5ce <oms_cli::bench::run_split::<oms_cli::write_out>+0xa1e>
   2a5c5:      	movq	%rbx, %rdi
   2a5c8:      	callq	*0x5b682(%rip)          # 0x85c50 <gettid+0x85c50>
   2a5ce:      	testq	%r12, %r12
   2a5d1:      	je	0x2a5dd <oms_cli::bench::run_split::<oms_cli::write_out>+0xa2d>
   2a5d3:      	movq	(%rsp), %rdi
   2a5d7:      	callq	*0x5b673(%rip)          # 0x85c50 <gettid+0x85c50>
   2a5dd:      	testq	%r15, %r15
   2a5e0:      	je	0x2a5eb <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3b>
   2a5e2:      	movq	%r14, %rdi
   2a5e5:      	callq	*0x5b665(%rip)          # 0x85c50 <gettid+0x85c50>
   2a5eb:      	addq	$0x8178, %rsp           # imm = 0x8178
   2a5f2:      	popq	%rbx
   2a5f3:      	popq	%r12
   2a5f5:      	popq	%r13
   2a5f7:      	popq	%r14
   2a5f9:      	popq	%r15
   2a5fb:      	popq	%rbp
   2a5fc:      	vzeroupper
   2a5ff:      	retq
   2a600:      	leaq	0x59fa9(%rip), %rdx     # 0x845b0 <anon.896cc437d3169de6eb549c0f432436cd.7.llvm.17658130469424924085>
   2a607:      	movl	$0x1000, %edi           # imm = 0x1000
   2a60c:      	movl	$0x1000, %esi           # imm = 0x1000
   2a611:      	callq	*0x5b681(%rip)          # 0x85c98 <gettid+0x85c98>
   2a617:      	leaq	0x59df2(%rip), %rdi     # 0x84410 <anon.455f06695d1778ce4868fb868d4ee402.1812.llvm.12776198589576859562+0x4d8>
   2a61e:      	callq	*0x5b7fc(%rip)          # 0x85e20 <gettid+0x85e20>
   2a624:      	leaq	0x59f85(%rip), %rdx     # 0x845b0 <anon.896cc437d3169de6eb549c0f432436cd.7.llvm.17658130469424924085>
   2a62b:      	movl	$0x1000, %esi           # imm = 0x1000
   2a630:      	callq	*0x5b662(%rip)          # 0x85c98 <gettid+0x85c98>
   2a636:      	movl	$0x1, %edi
   2a63b:      	movl	$0x25, %esi
   2a640:      	callq	*0x5b642(%rip)          # 0x85c88 <gettid+0x85c88>
   2a646:      	movl	$0x8, %edi
   2a64b:      	movq	%rbp, %rsi
   2a64e:      	callq	*0x5b634(%rip)          # 0x85c88 <gettid+0x85c88>
   2a654:      	int3
   2a655:      	int3
   2a656:      	int3
   2a657:      	int3
   2a658:      	int3
   2a659:      	int3
   2a65a:      	int3
   2a65b:      	int3
   2a65c:      	int3
   2a65d:      	int3
   2a65e:      	int3
   2a65f:      	int3
