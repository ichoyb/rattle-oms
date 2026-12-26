0000000000029ab0 <oms_cli::bench::run_split::<oms_cli::write_out>>:
   29ab0:      	pushq	%rbp
   29ab1:      	pushq	%r15
   29ab3:      	pushq	%r14
   29ab5:      	pushq	%r13
   29ab7:      	pushq	%r12
   29ab9:      	pushq	%rbx
   29aba:      	movq	%rsp, %r11
   29abd:      	subq	$0x8000, %r11           # imm = 0x8000
   29ac4:      	subq	$0x1000, %rsp           # imm = 0x1000
   29acb:      	movq	$0x0, (%rsp)
   29ad3:      	cmpq	%r11, %rsp
   29ad6:      	jne	0x29ac4 <oms_cli::bench::run_split::<oms_cli::write_out>+0x14>
   29ad8:      	subq	$0x188, %rsp            # imm = 0x188
   29adf:      	movq	%rdi, %rbx
   29ae2:      	movq	%rcx, 0x50(%rsp)
   29ae7:      	leaq	-0x1(%rcx), %rax
   29aeb:      	cmpq	$0x2710, %rax           # imm = 0x2710
   29af1:      	jae	0x29b6f <oms_cli::bench::run_split::<oms_cli::write_out>+0xbf>
   29af3:      	leaq	0x188(%rsp), %rdi
   29afb:      	callq	0x358a0 <oms_cli::protocol::load_stream>
   29b00:      	movq	0x188(%rsp), %rax
   29b08:      	movq	0x190(%rsp), %rdx
   29b10:      	movq	0x198(%rsp), %r14
   29b18:      	cmpq	$-0x1, %rax
   29b1c:      	je	0x29bb5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x105>
   29b22:      	movq	%rax, 0xa8(%rsp)
   29b2a:      	movl	0x1b4(%rsp), %esi
   29b31:      	leaq	0x188(%rsp), %rdi
   29b39:      	movq	%rdx, 0x48(%rsp)
   29b3e:      	movq	%r14, %rcx
   29b41:      	callq	0x31d00 <oms_cli::bench::validate_split>
   29b46:      	cmpq	$-0x1, 0x188(%rsp)
   29b4f:      	je	0x29bcd <oms_cli::bench::run_split::<oms_cli::write_out>+0x11d>
   29b51:      	movq	0x198(%rsp), %rax
   29b59:      	movq	%rax, 0x10(%rbx)
   29b5d:      	vmovups	0x188(%rsp), %xmm0
   29b66:      	vmovups	%xmm0, (%rbx)
   29b6a:      	jmp	0x2a4c2 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa12>
   29b6f:      	movl	$0x25, %edi
   29b74:      	callq	*0x5bf26(%rip)          # 0x85aa0 <gettid+0x85aa0>
   29b7a:      	testq	%rax, %rax
   29b7d:      	je	0x2a4fa <oms_cli::bench::run_split::<oms_cli::write_out>+0xa4a>
   29b83:      	vmovups	-0x2007f(%rip), %ymm0   # 0x9b0c <anon.455f06695d1778ce4868fb868d4ee402.1546.llvm.12776198589576859562+0x50c>
   29b8b:      	vmovups	%ymm0, (%rax)
   29b8f:      	movabsq	$0x30303030313d2e2e, %rcx # imm = 0x30303030313D2E2E
   29b99:      	movq	%rcx, 0x1d(%rax)
   29b9d:      	movq	$0x25, (%rbx)
   29ba4:      	movq	%rax, 0x8(%rbx)
   29ba8:      	movq	$0x25, 0x10(%rbx)
   29bb0:      	jmp	0x2a4d8 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa28>
   29bb5:      	movq	0x1a0(%rsp), %rax
   29bbd:      	movq	%rdx, (%rbx)
   29bc0:      	movq	%r14, 0x8(%rbx)
   29bc4:      	movq	%rax, 0x10(%rbx)
   29bc8:      	jmp	0x2a4d8 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa28>
   29bcd:      	movq	%r14, %rax
   29bd0:      	shlq	$0x4, %rax
   29bd4:      	leaq	(%rax,%rax,2), %r15
   29bd8:      	movq	%r14, 0x20(%rsp)
   29bdd:      	testq	%r14, %r14
   29be0:      	movq	%rbx, 0x40(%rsp)
   29be5:      	je	0x29c9c <oms_cli::bench::run_split::<oms_cli::write_out>+0x1ec>
   29beb:      	movq	%r15, %rdi
   29bee:      	callq	*0x5beac(%rip)          # 0x85aa0 <gettid+0x85aa0>
   29bf4:      	testq	%rax, %rax
   29bf7:      	je	0x2a50a <oms_cli::bench::run_split::<oms_cli::write_out>+0xa5a>
   29bfd:      	movq	%rax, 0x8(%rsp)
   29c02:      	addq	$0x2a, %rax
   29c06:      	movq	0x48(%rsp), %rcx
   29c0b:      	addq	$0x3d, %rcx
   29c0f:      	movq	0x20(%rsp), %rdx
   29c14:      	nopw	%cs:(%rax,%rax)
   29c20:      	cmpb	$0x1, -0x4(%rcx)
   29c24:      	ja	0x2a4ed <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3d>
   29c2a:      	movzbl	-0x3(%rcx), %esi
   29c2e:      	cmpw	$0x1, %si
   29c32:      	ja	0x2a4ed <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3d>
   29c38:      	movzbl	-0x2(%rcx), %edi
   29c3c:      	cmpw	$0x3, %di
   29c40:      	jae	0x2a4ed <oms_cli::bench::run_split::<oms_cli::write_out>+0xa3d>
   29c46:      	movzwl	%di, %edi
   29c49:      	shll	$0x8, %edi
   29c4c:      	movzwl	%si, %esi
   29c4f:      	orl	%edi, %esi
   29c51:      	movzbl	(%rcx), %edi
   29c54:      	movq	-0x35(%rcx), %r8
   29c58:      	movq	-0x25(%rcx), %r9
   29c5c:      	xorl	%r10d, %r10d
   29c5f:      	testq	%r9, %r9
   29c62:      	setne	%r10b
   29c66:      	movq	-0x1d(%rcx), %r11
   29c6a:      	xorl	%ebx, %ebx
   29c6c:      	testq	%r11, %r11
   29c6f:      	setne	%bl
   29c72:      	movq	%r10, -0x2a(%rax)
   29c76:      	movq	%r9, -0x22(%rax)
   29c7a:      	movq	%rbx, -0x1a(%rax)
   29c7e:      	movq	%r11, -0x12(%rax)
   29c82:      	movq	%r8, -0xa(%rax)
   29c86:      	movw	%si, -0x2(%rax)
   29c8a:      	movb	%dil, (%rax)
   29c8d:      	addq	$0x30, %rax
   29c91:      	addq	$0x40, %rcx
   29c95:      	decq	%rdx
   29c98:      	jne	0x29c20 <oms_cli::bench::run_split::<oms_cli::write_out>+0x170>
   29c9a:      	jmp	0x29ca6 <oms_cli::bench::run_split::<oms_cli::write_out>+0x1f6>
   29c9c:      	movl	$0x8, %eax
   29ca1:      	movq	%rax, 0x8(%rsp)
   29ca6:      	movb	$0x0, 0x17a(%rsp)
   29cae:      	movq	$0x1, 0x170(%rsp)
   29cba:      	movw	$0x200, 0x178(%rsp)     # imm = 0x200
   29cc4:      	vmovaps	-0x2070c(%rip), %ymm0   # 0x95c0 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x350>
   29ccc:      	vmovups	%ymm0, 0x150(%rsp)
   29cd5:      	vmovaps	-0x2077d(%rip), %ymm0   # 0x9560 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x2f0>
   29cdd:      	vmovups	%ymm0, 0x110(%rsp)
   29ce6:      	vmovaps	-0x207ee(%rip), %ymm0   # 0x9500 <core::unicode::unicode_data::white_space::WHITESPACE_MAP+0x290>
   29cee:      	vmovups	%ymm0, 0x130(%rsp)
   29cf7:      	leaq	0x188(%rsp), %rdi
   29cff:      	movl	$0x8000, %edx           # imm = 0x8000
   29d04:      	xorl	%esi, %esi
   29d06:      	vzeroupper
   29d09:      	callq	*0x5bdc1(%rip)          # 0x85ad0 <gettid+0x85ad0>
   29d0f:      	cmpq	$0x0, 0x20(%rsp)
   29d15:      	je	0x2a35f <oms_cli::bench::run_split::<oms_cli::write_out>+0x8af>
   29d1b:      	addq	0x8(%rsp), %r15
   29d20:      	movabsq	$-0x61c8864680b583eb, %rbp # imm = 0x9E3779B97F4A7C15
   29d2a:      	xorl	%eax, %eax
   29d2c:      	movq	0x5c145(%rip), %rcx     # 0x85e78 <gettid+0x85e78>
   29d33:      	leaq	0x60(%rsp), %r13
   29d38:      	leaq	0x110(%rsp), %rbx
   29d40:      	movq	0x5c139(%rip), %r12     # 0x85e80 <gettid+0x85e80>
   29d47:      	movq	%r15, 0xb0(%rsp)
   29d4f:      	movq	%rax, %rdx
   29d52:      	incq	%rax
   29d55:      	movq	%rax, 0xf0(%rsp)
   29d5d:      	movq	%rdx, 0xe8(%rsp)
   29d65:      	movq	%rdx, 0x58(%rsp)
   29d6a:      	movq	$0x0, 0x18(%rsp)
   29d73:      	callq	*%rcx
   29d75:      	movq	%rax, 0xc0(%rsp)
   29d7d:      	movl	%edx, 0xc8(%rsp)
   29d84:      	xorl	%r9d, %r9d
   29d87:      	movq	0x8(%rsp), %rdx
   29d8c:      	jmp	0x29da5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2f5>
   29d8e:      	nop
   29d90:      	addq	$0x30, %rdx
   29d94:      	incq	%r9
   29d97:      	movq	%rax, 0x18(%rsp)
   29d9c:      	cmpq	%r15, %rdx
   29d9f:      	je	0x2a1ea <oms_cli::bench::run_split::<oms_cli::write_out>+0x73a>
   29da5:      	movq	%r9, 0x10(%rsp)
   29daa:      	movq	%r13, %rdi
   29dad:      	movq	%rbx, %rsi
   29db0:      	movq	%rdx, 0x28(%rsp)
   29db5:      	callq	*%r12
   29db8:      	cmpb	$0x0, 0x60(%rsp)
   29dbd:      	je	0x29df0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x340>
   29dbf:      	movzbl	0x61(%rsp), %r10d
   29dc5:      	movl	$0xd00, %esi            # imm = 0xD00
   29dca:      	xorl	%r11d, %r11d
   29dcd:      	xorl	%eax, %eax
   29dcf:      	xorl	%ecx, %ecx
   29dd1:      	xorl	%edi, %edi
   29dd3:      	movq	0x10(%rsp), %r9
   29dd8:      	movq	0x28(%rsp), %rdx
   29ddd:      	jmp	0x2a06e <oms_cli::bench::run_split::<oms_cli::write_out>+0x5be>
   29de2:      	nopw	%cs:(%rax,%rax)
   29df0:      	movq	0x88(%rsp), %r10
   29df8:      	leaq	0x1(%r10), %r11
   29dfc:      	cmpq	$0x1000, %r11           # imm = 0x1000
   29e03:      	ja	0x2a2fe <oms_cli::bench::run_split::<oms_cli::write_out>+0x84e>
   29e09:      	movq	%r15, %r8
   29e0c:      	movq	0x68(%rsp), %r15
   29e11:      	testq	%r10, %r10
   29e14:      	je	0x29e4d <oms_cli::bench::run_split::<oms_cli::write_out>+0x39d>
   29e16:      	movq	0x78(%rsp), %rdx
   29e1b:      	movq	0x80(%rsp), %rbx
   29e23:      	movl	%r10d, %r14d
   29e26:      	andl	$0x3, %r14d
   29e2a:      	cmpq	$0x4, %r10
   29e2e:      	movq	%rdx, 0x100(%rsp)
   29e36:      	jae	0x29e80 <oms_cli::bench::run_split::<oms_cli::write_out>+0x3d0>
   29e38:      	xorl	%r12d, %r12d
   29e3b:      	movq	%r10, %rcx
   29e3e:      	movq	0x10(%rsp), %r9
   29e43:      	movq	0x28(%rsp), %rdx
   29e48:      	jmp	0x29fe9 <oms_cli::bench::run_split::<oms_cli::write_out>+0x539>
   29e4d:      	movq	%r15, 0x188(%rsp)
   29e55:      	movq	0x28(%rsp), %rdx
   29e5a:      	movq	0x20(%rdx), %rax
   29e5e:      	movl	$0xd02, %esi            # imm = 0xD02
   29e63:      	movb	$0x1, %cl
   29e65:      	movl	$0x1, %r11d
   29e6b:      	movl	$0x1, %r10d
   29e71:      	movl	$0x1, %edi
   29e76:      	movq	0x10(%rsp), %r9
   29e7b:      	jmp	0x2a06b <oms_cli::bench::run_split::<oms_cli::write_out>+0x5bb>
   29e80:      	movq	%r14, 0xf8(%rsp)
   29e88:      	movq	%r10, %rax
   29e8b:      	andq	$-0x4, %rax
   29e8f:      	movq	%rax, 0x108(%rsp)
   29e97:      	movq	%rdx, %rax
   29e9a:      	negq	%rax
   29e9d:      	movq	%r10, %rcx
   29ea0:      	addq	$-0x3, %r10
   29ea4:      	imulq	%rax, %r10
   29ea8:      	leaq	(,%rdx,4), %r11
   29eb0:      	leaq	-0x2(%rcx), %r14
   29eb4:      	imulq	%rax, %r14
   29eb8:      	leaq	-0x1(%rcx), %rbp
   29ebc:      	imulq	%rax, %rbp
   29ec0:      	movq	%rcx, 0xb8(%rsp)
   29ec8:      	imulq	%rdx, %rcx
   29ecc:      	negq	%rcx
   29ecf:      	xorl	%r12d, %r12d
   29ed2:      	jmp	0x29f15 <oms_cli::bench::run_split::<oms_cli::write_out>+0x465>
   29ed4:      	nopw	%cs:(%rax,%rax)
   29ee0:      	movq	%r15, %rax
   29ee3:      	subq	%rsi, %r13
   29ee6:      	subq	%rdx, %r13
   29ee9:      	movq	%r15, 0x1a0(%rsp,%r12,8)
   29ef1:      	movq	%r13, %r15
   29ef4:      	subq	%rax, %r15
   29ef7:      	addq	$0x4, %r12
   29efb:      	addq	%r11, %r10
   29efe:      	addq	%r11, %r14
   29f01:      	addq	%r11, %rbp
   29f04:      	addq	%r11, %rcx
   29f07:      	cmpq	%r12, 0x108(%rsp)
   29f0f:      	je	0x29fa5 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4f5>
   29f15:      	leaq	(%r15,%rcx), %rdi
   29f19:      	cmpq	%rbx, %rdi
   29f1c:      	jb	0x29f21 <oms_cli::bench::run_split::<oms_cli::write_out>+0x471>
   29f1e:      	movq	%rbx, %rdi
   29f21:      	movq	%rdi, 0x188(%rsp,%r12,8)
   29f29:      	movq	%r15, %r13
   29f2c:      	subq	%rdi, %r13
   29f2f:      	movq	%rbp, %rsi
   29f32:      	addq	%r13, %rsi
   29f35:      	cmpq	%rbx, %rsi
   29f38:      	jb	0x29f3d <oms_cli::bench::run_split::<oms_cli::write_out>+0x48d>
   29f3a:      	movq	%rbx, %rsi
   29f3d:      	movq	%rsi, 0x190(%rsp,%r12,8)
   29f45:      	leaq	(%r15,%rbp), %r8
   29f49:      	subq	%rdi, %r8
   29f4c:      	movq	%rbx, %rax
   29f4f:      	cmpq	%r8, %rbx
   29f52:      	jb	0x29f57 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4a7>
   29f54:      	movq	%r8, %rax
   29f57:      	movq	%r15, %rdx
   29f5a:      	subq	%rax, %rdx
   29f5d:      	subq	%rdi, %rdx
   29f60:      	addq	%r14, %rdx
   29f63:      	cmpq	%rbx, %rdx
   29f66:      	jb	0x29f6b <oms_cli::bench::run_split::<oms_cli::write_out>+0x4bb>
   29f68:      	movq	%rbx, %rdx
   29f6b:      	movq	%rdx, 0x198(%rsp,%r12,8)
   29f73:      	leaq	(%r15,%r14), %r8
   29f77:      	subq	%rax, %r8
   29f7a:      	subq	%rdi, %r8
   29f7d:      	movq	%rbx, %r9
   29f80:      	cmpq	%r8, %rbx
   29f83:      	jb	0x29f88 <oms_cli::bench::run_split::<oms_cli::write_out>+0x4d8>
   29f85:      	movq	%r8, %r9
   29f88:      	subq	%r9, %r15
   29f8b:      	subq	%rax, %r15
   29f8e:      	subq	%rdi, %r15
   29f91:      	addq	%r10, %r15
   29f94:      	cmpq	%rbx, %r15
   29f97:      	jb	0x29ee0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x430>
   29f9d:      	movq	%rbx, %r15
   29fa0:      	jmp	0x29ee0 <oms_cli::bench::run_split::<oms_cli::write_out>+0x430>
   29fa5:      	movq	0xf8(%rsp), %r14
   29fad:      	testq	%r14, %r14
   29fb0:      	movq	0x28(%rsp), %rdx
   29fb5:      	je	0x2a1bd <oms_cli::bench::run_split::<oms_cli::write_out>+0x70d>
   29fbb:      	movq	0xb8(%rsp), %r10
   29fc3:      	movq	%r10, %rcx
   29fc6:      	subq	%r12, %rcx
   29fc9:      	movq	0xb0(%rsp), %r8
   29fd1:      	movabsq	$-0x61c8864680b583eb, %rbp # imm = 0x9E3779B97F4A7C15
   29fdb:      	leaq	0x60(%rsp), %r13
   29fe0:      	movq	0x10(%rsp), %r9
   29fe5:      	leaq	0x1(%r10), %r11
   29fe9:      	leaq	(%rsp,%r12,8), %rax
   29fed:      	addq	$0x188, %rax            # imm = 0x188
   29ff3:      	movq	0x100(%rsp), %r12
   29ffb:      	imulq	%r12, %rcx
   29fff:      	negq	%rcx
   2a002:      	xorl	%esi, %esi
   2a004:      	nopw	%cs:(%rax,%rax)
   2a010:      	leaq	(%r15,%rcx), %rdi
   2a014:      	cmpq	%rbx, %rdi
   2a017:      	cmovaeq	%rbx, %rdi
   2a01b:      	movq	%rdi, (%rax,%rsi,8)
   2a01f:      	subq	%rdi, %r15
   2a022:      	incq	%rsi
   2a025:      	addq	%r12, %rcx
   2a028:      	cmpq	%rsi, %r14
   2a02b:      	jne	0x2a010 <oms_cli::bench::run_split::<oms_cli::write_out>+0x560>
   2a02d:      	movq	%r15, 0x188(%rsp,%r10,8)
   2a035:      	movq	0x20(%rdx), %rax
   2a039:      	movl	$0x1, %edi
   2a03e:      	testq	%r11, %r11
   2a041:      	movq	0x5be38(%rip), %r12     # 0x85e80 <gettid+0x85e80>
   2a048:      	je	0x2a056 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5a6>
   2a04a:      	movl	$0xd02, %esi            # imm = 0xD02
   2a04f:      	movb	$0x1, %cl
   2a051:      	movq	%r11, %r10
   2a054:      	jmp	0x2a063 <oms_cli::bench::run_split::<oms_cli::write_out>+0x5b3>
   2a056:      	movl	$0xd00, %esi            # imm = 0xD00
   2a05b:      	xorl	%r11d, %r11d
   2a05e:      	xorl	%r10d, %r10d
   2a061:      	xorl	%ecx, %ecx
   2a063:      	leaq	0x110(%rsp), %rbx
   2a06b:      	movq	%r8, %r15
   2a06e:      	movq	0x18(%rsp), %r8
   2a073:      	addq	%r9, %r8
   2a076:      	imulq	%rbp, %r8
   2a07a:      	rorxq	$0x25, %r8, %r8
   2a080:      	addq	%rsi, %r8
   2a083:      	imulq	%rbp, %r8
   2a087:      	rorxq	$0x25, %r8, %rsi
   2a08d:      	addq	%rdi, %rsi
   2a090:      	imulq	%rbp, %rsi
   2a094:      	rorxq	$0x25, %rsi, %rsi
   2a09a:      	addq	%r10, %rsi
   2a09d:      	imulq	%rbp, %rsi
   2a0a1:      	rorxq	$0x25, %rsi, %rsi
   2a0a7:      	addq	%rax, %rsi
   2a0aa:      	imulq	%rbp, %rsi
   2a0ae:      	rorxq	$0x25, %rsi, %rax
   2a0b4:      	imulq	%rbp, %rax
   2a0b8:      	rorxq	$0x25, %rax, %rax
   2a0be:      	testb	%cl, %cl
   2a0c0:      	je	0x29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a0c6:      	testq	%r11, %r11
   2a0c9:      	je	0x29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a0cf:      	leaq	(,%r11,8), %rdi
   2a0d7:      	addq	$-0x8, %rdi
   2a0db:      	movl	%edi, %esi
   2a0dd:      	shrl	$0x3, %esi
   2a0e0:      	incl	%esi
   2a0e2:      	andl	$0x7, %esi
   2a0e5:      	je	0x2a123 <oms_cli::bench::run_split::<oms_cli::write_out>+0x673>
   2a0e7:      	shll	$0x3, %esi
   2a0ea:      	leaq	0x188(%rsp), %rcx
   2a0f2:      	nopw	%cs:(%rax,%rax)
   2a100:      	addq	(%rcx), %rax
   2a103:      	addq	$0x8, %rcx
   2a107:      	imulq	%rbp, %rax
   2a10b:      	rorxq	$0x25, %rax, %rax
   2a111:      	addq	$-0x8, %rsi
   2a115:      	jne	0x2a100 <oms_cli::bench::run_split::<oms_cli::write_out>+0x650>
   2a117:      	cmpq	$0x38, %rdi
   2a11b:      	jb	0x29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a121:      	jmp	0x2a135 <oms_cli::bench::run_split::<oms_cli::write_out>+0x685>
   2a123:      	leaq	0x188(%rsp), %rcx
   2a12b:      	cmpq	$0x38, %rdi
   2a12f:      	jb	0x29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a135:      	leaq	(%rsp,%r11,8), %rsi
   2a139:      	addq	$0x188, %rsi            # imm = 0x188
   2a140:      	addq	(%rcx), %rax
   2a143:      	imulq	%rbp, %rax
   2a147:      	rorxq	$0x25, %rax, %rax
   2a14d:      	addq	0x8(%rcx), %rax
   2a151:      	imulq	%rbp, %rax
   2a155:      	rorxq	$0x25, %rax, %rax
   2a15b:      	addq	0x10(%rcx), %rax
   2a15f:      	imulq	%rbp, %rax
   2a163:      	rorxq	$0x25, %rax, %rax
   2a169:      	addq	0x18(%rcx), %rax
   2a16d:      	imulq	%rbp, %rax
   2a171:      	rorxq	$0x25, %rax, %rax
   2a177:      	addq	0x20(%rcx), %rax
   2a17b:      	imulq	%rbp, %rax
   2a17f:      	rorxq	$0x25, %rax, %rax
   2a185:      	addq	0x28(%rcx), %rax
   2a189:      	imulq	%rbp, %rax
   2a18d:      	rorxq	$0x25, %rax, %rax
   2a193:      	addq	0x30(%rcx), %rax
   2a197:      	imulq	%rbp, %rax
   2a19b:      	rorxq	$0x25, %rax, %rax
   2a1a1:      	addq	0x38(%rcx), %rax
   2a1a5:      	addq	$0x40, %rcx
   2a1a9:      	imulq	%rbp, %rax
   2a1ad:      	rorxq	$0x25, %rax, %rax
   2a1b3:      	cmpq	%rsi, %rcx
   2a1b6:      	jne	0x2a140 <oms_cli::bench::run_split::<oms_cli::write_out>+0x690>
   2a1b8:      	jmp	0x29d90 <oms_cli::bench::run_split::<oms_cli::write_out>+0x2e0>
   2a1bd:      	movq	0xb0(%rsp), %r8
   2a1c5:      	movabsq	$-0x61c8864680b583eb, %rbp # imm = 0x9E3779B97F4A7C15
   2a1cf:      	leaq	0x60(%rsp), %r13
   2a1d4:      	movq	0x10(%rsp), %r9
   2a1d9:      	movq	0xb8(%rsp), %r10
   2a1e1:      	leaq	0x1(%r10), %r11
   2a1e5:      	jmp	0x2a02d <oms_cli::bench::run_split::<oms_cli::write_out>+0x57d>
   2a1ea:      	leaq	0xc0(%rsp), %rdi
   2a1f2:      	callq	*0x5bc90(%rip)          # 0x85e88 <gettid+0x85e88>
   2a1f8:      	movl	%edx, %ecx
   2a1fa:      	movq	%rax, %rdx
   2a1fd:      	movl	$0x3b9aca00, %eax       # imm = 0x3B9ACA00
   2a202:      	mulxq	%rax, %rax, %rdx
   2a207:      	movl	%ecx, %ecx
   2a209:      	addq	%rax, %rcx
   2a20c:      	adcq	$0x0, %rdx
   2a210:      	movq	%rcx, 0x30(%rsp)
   2a215:      	movq	%rdx, 0x38(%rsp)
   2a21a:      	leaq	0x58(%rsp), %rax
   2a21f:      	movq	%rax, 0x60(%rsp)
   2a224:      	movq	0x5bb6d(%rip), %rax     # 0x85d98 <gettid+0x85d98>
   2a22b:      	movq	%rax, 0x68(%rsp)
   2a230:      	leaq	0x18(%rsp), %rax
   2a235:      	movq	%rax, 0x70(%rsp)
   2a23a:      	movq	0x5ba37(%rip), %rax     # 0x85c78 <gettid+0x85c78>
   2a241:      	movq	%rax, 0x78(%rsp)
   2a246:      	leaq	0x30(%rsp), %rax
   2a24b:      	movq	%rax, 0x80(%rsp)
   2a253:      	movq	0x5bad6(%rip), %rax     # 0x85d30 <gettid+0x85d30>
   2a25a:      	movq	%rax, 0x88(%rsp)
   2a262:      	leaq	0x90(%rsp), %rdi
   2a26a:      	leaq	-0x24460(%rip), %rsi    # 0x5e11 <anon.ccccb9d9c5d2aa24a7389c7a482dcaf9.143.llvm.7998865591765960836+0x287>
   2a271:      	movq	%r13, %rdx
   2a274:      	callq	*0x5b8ee(%rip)          # 0x85b68 <gettid+0x85b68>
   2a27a:      	movq	0x90(%rsp), %r12
   2a282:      	movq	0x98(%rsp), %r13
   2a28a:      	movq	0xa0(%rsp), %rdx
   2a292:      	leaq	0xd0(%rsp), %rdi
   2a29a:      	movq	%r13, %rsi
   2a29d:      	callq	0x30d00 <oms_cli::write_out>
   2a2a2:      	cmpq	$-0x1, 0xd0(%rsp)
   2a2ab:      	jne	0x2a483 <oms_cli::bench::run_split::<oms_cli::write_out>+0x9d3>
   2a2b1:      	testq	%r12, %r12
   2a2b4:      	je	0x2a2bf <oms_cli::bench::run_split::<oms_cli::write_out>+0x80f>
   2a2b6:      	movq	%r13, %rdi
   2a2b9:      	callq	*0x5b7f1(%rip)          # 0x85ab0 <gettid+0x85ab0>
   2a2bf:      	movq	0xe8(%rsp), %rax
   2a2c7:      	cmpq	0x50(%rsp), %rax
   2a2cc:      	movq	0xf0(%rsp), %rax
   2a2d4:      	movq	0x5bb9d(%rip), %rcx     # 0x85e78 <gettid+0x85e78>
   2a2db:      	leaq	0x60(%rsp), %r13
   2a2e0:      	movq	0x5bb99(%rip), %r12     # 0x85e80 <gettid+0x85e80>
   2a2e7:      	jne	0x29d4f <oms_cli::bench::run_split::<oms_cli::write_out>+0x29f>
   2a2ed:      	movq	0x40(%rsp), %rax
   2a2f2:      	movq	$-0x1, (%rax)
   2a2f9:      	jmp	0x2a4af <oms_cli::bench::run_split::<oms_cli::write_out>+0x9ff>
   2a2fe:      	movb	$0x1d, 0x30(%rsp)
   2a303:      	leaq	0x30(%rsp), %rax
   2a308:      	movq	%rax, 0xd0(%rsp)
   2a310:      	leaq	0xbfa9(%rip), %rax      # 0x362c0 <<oms_core::types::DenyReason as core::fmt::Debug>::fmt>
   2a317:      	movq	%rax, 0xd8(%rsp)
   2a31f:      	leaq	-0x25285(%rip), %rsi    # 0x50a1 <anon.b73d686095d6ff76eca06c7da792cfe3.102.llvm.4198764712896087587+0x4c>
   2a326:      	leaq	0x90(%rsp), %rdi
   2a32e:      	leaq	0xd0(%rsp), %rdx
   2a336:      	callq	*0x5b82c(%rip)          # 0x85b68 <gettid+0x85b68>
   2a33c:      	movq	0xa0(%rsp), %rax
   2a344:      	vmovaps	0x90(%rsp), %xmm0
   2a34d:      	movq	0x40(%rsp), %rcx
   2a352:      	vmovups	%xmm0, (%rcx)
   2a356:      	movq	%rax, 0x10(%rcx)
   2a35a:      	jmp	0x2a4af <oms_cli::bench::run_split::<oms_cli::write_out>+0x9ff>
   2a35f:      	incq	0x50(%rsp)
   2a364:      	xorl	%r14d, %r14d
   2a367:      	leaq	0x60(%rsp), %rbp
   2a36c:      	movq	0x5b7f5(%rip), %r15     # 0x85b68 <gettid+0x85b68>
   2a373:      	leaq	0xd0(%rsp), %rbx
   2a37b:      	jmp	0x2a38e <oms_cli::bench::run_split::<oms_cli::write_out>+0x8de>
   2a37d:      	nopl	(%rax)
   2a380:      	incq	%r14
   2a383:      	cmpq	%r14, 0x50(%rsp)
   2a388:      	je	0x2a2ed <oms_cli::bench::run_split::<oms_cli::write_out>+0x83d>
   2a38e:      	movq	%r14, 0x58(%rsp)
   2a393:      	movq	$0x0, 0x18(%rsp)
   2a39c:      	callq	*0x5bad6(%rip)          # 0x85e78 <gettid+0x85e78>
   2a3a2:      	movq	%rax, 0xc0(%rsp)
   2a3aa:      	movl	%edx, 0xc8(%rsp)
   2a3b1:      	leaq	0xc0(%rsp), %rdi
   2a3b9:      	callq	*0x5bac9(%rip)          # 0x85e88 <gettid+0x85e88>
   2a3bf:      	movl	%edx, %ecx
   2a3c1:      	movq	%rax, %rdx
   2a3c4:      	movl	$0x3b9aca00, %eax       # imm = 0x3B9ACA00
   2a3c9:      	mulxq	%rax, %rax, %rdx
   2a3ce:      	movl	%ecx, %ecx
   2a3d0:      	addq	%rax, %rcx
   2a3d3:      	adcq	$0x0, %rdx
   2a3d7:      	movq	%rcx, 0x30(%rsp)
   2a3dc:      	movq	%rdx, 0x38(%rsp)
   2a3e1:      	leaq	0x58(%rsp), %rax
   2a3e6:      	movq	%rax, 0x60(%rsp)
   2a3eb:      	movq	0x5b9a6(%rip), %rax     # 0x85d98 <gettid+0x85d98>
   2a3f2:      	movq	%rax, 0x68(%rsp)
   2a3f7:      	leaq	0x18(%rsp), %rax
   2a3fc:      	movq	%rax, 0x70(%rsp)
   2a401:      	movq	0x5b870(%rip), %rax     # 0x85c78 <gettid+0x85c78>
   2a408:      	movq	%rax, 0x78(%rsp)
   2a40d:      	leaq	0x30(%rsp), %rax
   2a412:      	movq	%rax, 0x80(%rsp)
   2a41a:      	movq	0x5b90f(%rip), %rax     # 0x85d30 <gettid+0x85d30>
   2a421:      	movq	%rax, 0x88(%rsp)
   2a429:      	leaq	0x90(%rsp), %rdi
   2a431:      	leaq	-0x24627(%rip), %rsi    # 0x5e11 <anon.ccccb9d9c5d2aa24a7389c7a482dcaf9.143.llvm.7998865591765960836+0x287>
   2a438:      	movq	%rbp, %rdx
   2a43b:      	callq	*%r15
   2a43e:      	movq	0x90(%rsp), %r12
   2a446:      	movq	0x98(%rsp), %r13
   2a44e:      	movq	0xa0(%rsp), %rdx
   2a456:      	movq	%rbx, %rdi
   2a459:      	movq	%r13, %rsi
   2a45c:      	callq	0x30d00 <oms_cli::write_out>
   2a461:      	cmpq	$-0x1, 0xd0(%rsp)
   2a46a:      	jne	0x2a483 <oms_cli::bench::run_split::<oms_cli::write_out>+0x9d3>
   2a46c:      	testq	%r12, %r12
   2a46f:      	je	0x2a380 <oms_cli::bench::run_split::<oms_cli::write_out>+0x8d0>
   2a475:      	movq	%r13, %rdi
   2a478:      	callq	*0x5b632(%rip)          # 0x85ab0 <gettid+0x85ab0>
   2a47e:      	jmp	0x2a380 <oms_cli::bench::run_split::<oms_cli::write_out>+0x8d0>
   2a483:      	movq	0xe0(%rsp), %rax
   2a48b:      	movq	0x40(%rsp), %rcx
   2a490:      	movq	%rax, 0x10(%rcx)
   2a494:      	vmovups	0xd0(%rsp), %xmm0
   2a49d:      	vmovups	%xmm0, (%rcx)
   2a4a1:      	testq	%r12, %r12
   2a4a4:      	je	0x2a4af <oms_cli::bench::run_split::<oms_cli::write_out>+0x9ff>
   2a4a6:      	movq	%r13, %rdi
   2a4a9:      	callq	*0x5b601(%rip)          # 0x85ab0 <gettid+0x85ab0>
   2a4af:      	cmpq	$0x0, 0x20(%rsp)
   2a4b5:      	je	0x2a4c2 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa12>
   2a4b7:      	movq	0x8(%rsp), %rdi
   2a4bc:      	callq	*0x5b5ee(%rip)          # 0x85ab0 <gettid+0x85ab0>
   2a4c2:      	cmpq	$0x0, 0xa8(%rsp)
   2a4cb:      	je	0x2a4d8 <oms_cli::bench::run_split::<oms_cli::write_out>+0xa28>
   2a4cd:      	movq	0x48(%rsp), %rdi
   2a4d2:      	callq	*0x5b5d8(%rip)          # 0x85ab0 <gettid+0x85ab0>
   2a4d8:      	addq	$0x8188, %rsp           # imm = 0x8188
   2a4df:      	popq	%rbx
   2a4e0:      	popq	%r12
   2a4e2:      	popq	%r13
   2a4e4:      	popq	%r14
   2a4e6:      	popq	%r15
   2a4e8:      	popq	%rbp
   2a4e9:      	vzeroupper
   2a4ec:      	retq
   2a4ed:      	leaq	0x59df4(%rip), %rdi     # 0x842e8 <anon.455f06695d1778ce4868fb868d4ee402.1812.llvm.12776198589576859562+0x4f0>
   2a4f4:      	callq	*0x5b786(%rip)          # 0x85c80 <gettid+0x85c80>
   2a4fa:      	movl	$0x1, %edi
   2a4ff:      	movl	$0x25, %esi
   2a504:      	callq	*0x5b5de(%rip)          # 0x85ae8 <gettid+0x85ae8>
   2a50a:      	movl	$0x8, %edi
   2a50f:      	movq	%r15, %rsi
   2a512:      	callq	*0x5b5d0(%rip)          # 0x85ae8 <gettid+0x85ae8>
   2a518:      	int3
   2a519:      	int3
   2a51a:      	int3
   2a51b:      	int3
   2a51c:      	int3
   2a51d:      	int3
   2a51e:      	int3
   2a51f:      	int3
