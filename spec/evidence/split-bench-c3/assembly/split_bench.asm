0000000000004000 <split_bench::main>:
    4000:      	leaq	-0x81d0(%rsp), %rax
    4008:      	cmpq	%r15, %rax
    400b:      	jl	0x188b0 <_overflow>
    4011:      	subq	$0x81c8, %rsp           # imm = 0x81C8
    4018:      	movq	%rbx, 0x81c0(%rsp)
    4020:      	movq	%rbp, 0x81b8(%rsp)
    4028:      	movq	%r12, 0x81b0(%rsp)
    4030:      	movq	%r13, 0x81a8(%rsp)
    4038:      	leaq	0x100(%rsp), %rbp
    4040:      	leaq	0x1e059(%rip), %rbx     # 0x220a0 <std::io::shared_stream::OUTPUT>
    4047:      	leaq	0x434(%rbx), %rdi
    404e:      	movl	$0x1, %esi
    4053:      	movl	%esi, (%rdi)
    4055:      	movq	$0x10, 0x7f00(%rbp)
    4060:      	vxorps	%xmm0, %xmm0, %xmm0
    4064:      	vmovups	%xmm0, 0x7f08(%rbp)
    406c:      	leaq	0x7f58(%rbp), %rdi
    4073:      	leaq	0x7f00(%rbp), %rsi
    407a:      	callq	0x94a0 <std::io::input::impl-Read-for-Stdin::read_to_end>
    407f:      	cmpb	$-0x1, %al
    4082:      	jne	0x5483 <split_bench::main+0x1483>
    4088:      	movq	0x7f10(%rbp), %rsi
    408f:      	movq	%rsi, 0x8040(%rbp)
    4096:      	cmpq	$0x20, %rsi
    409a:      	jb	0x53d1 <split_bench::main+0x13d1>
    40a0:      	movq	0x7f00(%rbp), %r12
    40a7:      	leaq	0x1dfb2(%rip), %rax     # 0x22060
    40ae:      	movq	(%rax), %rax
    40b1:      	movq	(%rax), %rax
    40b4:      	cmpq	%rax, (%r12)
    40b8:      	jne	0x53df <split_bench::main+0x13df>
    40be:      	cmpb	$0x2, 0x8(%r12)
    40c4:      	jne	0x53f2 <split_bench::main+0x13f2>
    40ca:      	cmpb	$0x0, 0x9(%r12)
    40d0:      	jne	0x5400 <split_bench::main+0x1400>
    40d6:      	cmpb	$0x0, 0xa(%r12)
    40dc:      	jne	0x5400 <split_bench::main+0x1400>
    40e2:      	cmpb	$0x0, 0xb(%r12)
    40e8:      	jne	0x5400 <split_bench::main+0x1400>
    40ee:      	movq	%rbx, 0x8090(%rbp)
    40f5:      	leaq	-0x20(%rsi), %rbx
    40f9:      	testb	$0x3f, %bl
    40fc:      	jne	0x540e <split_bench::main+0x140e>
    4102:      	shrq	$0x6, %rbx
    4106:      	movq	%r12, %rdi
    4109:      	movl	$0x14, %edx
    410e:      	callq	0x66a0 <split_bench::word>
    4113:      	cmpq	%rbx, %rax
    4116:      	jne	0x540e <split_bench::main+0x140e>
    411c:      	testq	%rbx, %rbx
    411f:      	je	0x541c <split_bench::main+0x141c>
    4125:      	movabsq	$0x1c71c71c71c71c7, %rax # imm = 0x1C71C71C71C71C7
    412f:      	cmpq	%rax, %rbx
    4132:      	ja	0x547c <split_bench::main+0x147c>
    4138:      	leaq	(%rbx,%rbx,8), %rsi
    413c:      	shlq	$0x3, %rsi
    4140:      	leaq	-0x1cd7(%rip), %r13     # 0x2470
    4147:      	movq	%r13, %rdi
    414a:      	movl	$0x8, %edx
    414f:      	callq	0xb000 <heap::alloc::impl-Allocator-for-Heap::allocate>
    4154:      	movq	%rdx, %r11
    4157:      	cmpq	$0x1, %rax
    415b:      	je	0x547c <split_bench::main+0x147c>
    4161:      	movq	%r13, 0x8068(%rbp)
    4168:      	xorl	%r13d, %r13d
    416b:      	movq	%rbx, 0x8088(%rbp)
    4172:      	xorl	%r10d, %r10d
    4175:      	movq	%r13, 0x8080(%rbp)
    417c:      	movq	%rbx, 0x8058(%rbp)
    4183:      	movq	0x8040(%rbp), %rsi
    418a:      	leaq	(,%r10,8), %rbx
    4192:      	cmpb	$0xd, 0x20(%r12,%rbx,8)
    4198:      	jne	0x5425 <split_bench::main+0x1425>
    419e:      	cmpb	$0x1, 0x21(%r12,%rbx,8)
    41a4:      	ja	0x542e <split_bench::main+0x142e>
    41aa:      	cmpb	$0x1, 0x22(%r12,%rbx,8)
    41b0:      	ja	0x542e <split_bench::main+0x142e>
    41b6:      	cmpb	$0x2, 0x23(%r12,%rbx,8)
    41bc:      	ja	0x542e <split_bench::main+0x142e>
    41c2:      	cmpb	$0x0, 0x26(%r12,%rbx,8)
    41c8:      	jne	0x5437 <split_bench::main+0x1437>
    41ce:      	cmpb	$0x0, 0x27(%r12,%rbx,8)
    41d4:      	jne	0x5437 <split_bench::main+0x1437>
    41da:      	movq	%r10, %r8
    41dd:      	shlq	$0x6, %r8
    41e1:      	leaq	0x30(%r8), %r9
    41e5:      	cmpq	%rsi, %r9
    41e8:      	ja	0x544e <split_bench::main+0x144e>
    41ee:      	movq	%rsi, %r10
    41f1:      	subq	%r9, %r10
    41f4:      	cmpq	$0x8, %r10
    41f8:      	jb	0x544e <split_bench::main+0x144e>
    41fe:      	movq	$0x0, 0x7f60(%rbp)
    4209:      	movq	0x30(%r12,%rbx,8), %rcx
    420e:      	cmpq	%r13, %rcx
    4211:      	jb	0x5440 <split_bench::main+0x1440>
    4217:      	leaq	0x48(%r8), %r9
    421b:      	cmpq	%rsi, %r9
    421e:      	ja	0x544e <split_bench::main+0x144e>
    4224:      	movq	%rsi, %r10
    4227:      	subq	%r9, %r10
    422a:      	cmpq	$0x8, %r10
    422e:      	jb	0x544e <split_bench::main+0x144e>
    4234:      	movq	$0x0, 0x7f60(%rbp)
    423f:      	addq	$0x50, %r8
    4243:      	cmpq	%rsi, %r8
    4246:      	ja	0x544e <split_bench::main+0x144e>
    424c:      	movq	%rsi, %r9
    424f:      	subq	%r8, %r9
    4252:      	cmpq	$0x8, %r9
    4256:      	jb	0x544e <split_bench::main+0x144e>
    425c:      	movq	0x8080(%rbp), %r10
    4263:      	movq	0x48(%r12,%rbx,8), %rax
    4268:      	movq	0x38(%r12,%rbx,8), %rdx
    426d:      	movq	$0x0, 0x7f60(%rbp)
    4278:      	movq	0x50(%r12,%rbx,8), %rdi
    427d:      	movzbl	0x25(%r12,%rbx,8), %r13d
    4283:      	movzbl	0x23(%r12,%rbx,8), %r8d
    4289:      	cmpq	0x8088(%rbp), %r10
    4290:      	je	0x528d <split_bench::main+0x128d>
    4296:      	shlq	$0x8, %r13
    429a:      	cmpb	$0x2, %r8b
    429e:      	movl	$0x0, %r8d
    42a4:      	sete	%r8b
    42a8:      	shlq	$0x10, %r8
    42ac:      	orq	%r8, %r13
    42af:      	addq	%r10, %rbx
    42b2:      	movq	%rdx, (%r11,%rbx,8)
    42b6:      	movq	$0x1, 0x8(%r11,%rbx,8)
    42bf:      	movq	$0x1, 0x10(%r11,%rbx,8)
    42c8:      	movq	$0x1, 0x18(%r11,%rbx,8)
    42d1:      	movq	$0x3e8, 0x20(%r11,%rbx,8) # imm = 0x3E8
    42da:      	testq	%rax, %rax
    42dd:      	movl	$0x0, %r8d
    42e3:      	setne	%r8b
    42e7:      	movq	%r8, 0x28(%r11,%rbx,8)
    42ec:      	movq	%rax, 0x30(%r11,%rbx,8)
    42f1:      	movq	%rdi, 0x38(%r11,%rbx,8)
    42f6:      	movq	%r13, 0x40(%r11,%rbx,8)
    42fb:      	incq	%r10
    42fe:      	movq	%r10, 0x8080(%rbp)
    4305:      	movq	%rcx, %r13
    4308:      	cmpq	0x8058(%rbp), %r10
    430f:      	jb	0x418a <split_bench::main+0x18a>
    4315:      	movq	%r11, 0x8070(%rbp)
    431c:      	leaq	0x1003b88d(%rip), %r8   # 0x1003fbb0 <_input_bounds>
    4323:      	movq	(%r8), %r11
    4326:      	movq	0x8(%r8), %r9
    432a:      	subq	%r11, %r9
    432d:      	movq	0x18(%r8), %r10
    4331:      	movq	0x20(%r8), %r8
    4335:      	subq	%r10, %r8
    4338:      	shrq	$0x3, %r8
    433c:      	decq	%r8
    433f:      	movq	%r11, 0x7f20(%rbp)
    4346:      	movq	%r9, 0x7f28(%rbp)
    434d:      	movq	%r10, 0x7f30(%rbp)
    4354:      	movq	%r8, 0x7f38(%rbp)
    435b:      	movq	$0x0, 0x7f40(%rbp)
    4366:      	leaq	0x7f20(%rbp), %rdi
    436d:      	movl	$0x1, %esi
    4372:      	callq	0x67d0 <core::iter::iterator::Iterator::nth#e2750f2fadae9400>
    4377:      	movq	%rax, %rbx
    437a:      	movq	%rdx, %r13
    437d:      	testq	%rax, %rax
    4380:      	jne	0x43dc <split_bench::main+0x3dc>
    4382:      	xorl	%r12d, %r12d
    4385:      	xorl	%r8d, %r8d
    4388:      	movl	$0x1000, %r9d           # imm = 0x1000
    438e:      	movq	%r9, %r10
    4391:      	subq	%r8, %r10
    4394:      	cmpq	$0x2, %r10
    4398:      	jae	0x4463 <split_bench::main+0x463>
    439e:      	movq	$0x0, (%rsp,%r8,8)
    43a6:      	incq	%r8
    43a9:      	cmpq	$0x1000, %r8            # imm = 0x1000
    43b0:      	jb	0x439e <split_bench::main+0x39e>
    43b2:      	testq	%r12, %r12
    43b5:      	je	0x44b9 <split_bench::main+0x4b9>
    43bb:      	movq	%r12, 0x8058(%rbp)
    43c2:      	movq	$0x0, 0x7f50(%rbp)
    43cd:      	movabsq	$-0x61c8864680b583eb, %r12 # imm = 0x9E3779B97F4A7C15
    43d7:      	jmp	0x51b3 <split_bench::main+0x11b3>
    43dc:      	movq	%rbx, %rdi
    43df:      	movq	%rcx, %rsi
    43e2:      	callq	0x15eb0 <core::str::parse::impl-FromStr-for-usize::from_str>
    43e7:      	movq	%rdx, %r12
    43ea:      	cmpb	$0x1, %al
    43ed:      	je	0x5483 <split_bench::main+0x1483>
    43f3:      	leaq	-0x1(%rdx), %r8
    43f7:      	cmpq	$0x270f, %r8            # imm = 0x270F
    43fe:      	ja	0x5475 <split_bench::main+0x1475>
    4404:      	movq	0x7f40(%rbp), %rsi
    440b:      	testq	%rsi, %rsi
    440e:      	je	0x4429 <split_bench::main+0x429>
    4410:      	movq	$0x0, 0x7f40(%rbp)
    441b:      	leaq	0x7f20(%rbp), %rdi
    4422:      	callq	0x67d0 <core::iter::iterator::Iterator::nth#e2750f2fadae9400>
    4427:      	jmp	0x4435 <split_bench::main+0x435>
    4429:      	leaq	0x7f20(%rbp), %rdi
    4430:      	callq	0x80b0 <std::env::impl-Iterator-for-Args::next>
    4435:      	testq	%rax, %rax
    4438:      	jne	0x545c <split_bench::main+0x145c>
    443e:      	testq	%r13, %r13
    4441:      	je	0x4385 <split_bench::main+0x385>
    4447:      	movq	0x8068(%rbp), %rdi
    444e:      	movq	%rbx, %rsi
    4451:      	movq	%r13, %rdx
    4454:      	movl	$0x1, %ecx
    4459:      	callq	0x117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    445e:      	jmp	0x4385 <split_bench::main+0x385>
    4463:      	cmpq	%r9, %r8
    4466:      	jae	0x439e <split_bench::main+0x39e>
    446c:      	leaq	(%rsp,%r8,8), %r9
    4470:      	shlq	$0x3, %r10
    4474:      	xorl	%r8d, %r8d
    4477:      	andl	$0xff, %r8d
    447e:      	movabsq	$0x101010101010101, %r11 # imm = 0x101010101010101
    4488:      	imulq	%r11, %r8
    448c:      	vmovq	%r8, %xmm0
    4491:      	vpshufd	$0x44, %xmm0, %xmm1     # xmm1 = xmm0[0,1,0,1]
    4496:      	vpbroadcastq	%xmm0, %ymm0
    449b:      	cmpq	$0x20, %r10
    449f:      	ja	0x5322 <split_bench::main+0x1322>
    44a5:      	vmovups	%xmm1, (%r9)
    44aa:      	addq	$-0x10, %r10
    44ae:      	vmovups	%xmm1, (%r9,%r10)
    44b4:      	jmp	0x43b2 <split_bench::main+0x3b2>
    44b9:      	movq	0x8068(%rbp), %rdi
    44c0:      	movl	$0x2000, %esi           # imm = 0x2000
    44c5:      	movl	$0x1, %edx
    44ca:      	vzeroupper
    44cd:      	callq	0xb000 <heap::alloc::impl-Allocator-for-Heap::allocate>
    44d2:      	cmpq	$0x1, %rax
    44d6:      	je	0x547c <split_bench::main+0x147c>
    44dc:      	movq	%rdx, 0x7f60(%rbp)
    44e3:      	movq	$0x2000, 0x7f68(%rbp)   # imm = 0x2000
    44ee:      	movq	$0x0, 0x7f70(%rbp)
    44f9:      	movq	$0x2000, 0x7f78(%rbp)   # imm = 0x2000
    4504:      	movabsq	$-0x61c8864680b583eb, %r12 # imm = 0x9E3779B97F4A7C15
    450e:      	movq	$0x0, 0x8060(%rbp)
    4519:      	xorl	%ebx, %ebx
    451b:      	jmp	0x4932 <split_bench::main+0x932>
    4520:      	shrq	$0x8, %rax
    4524:      	movzbl	%al, %r8d
    4528:      	cmpq	$0x8, %r8
    452c:      	movl	$0x1d1a, %r9d           # imm = 0x1D1A
    4532:      	movabsq	$0x1918170a09080701, %rax # imm = 0x1918170A09080701
    453c:      	cmovbq	%rax, %r9
    4540:      	shlq	$0x3, %r8
    4544:      	shrxq	%r8, %r9, %r8
    4549:      	movzbl	%r8b, %ecx
    454d:      	xorl	%eax, %eax
    454f:      	movq	%rax, 0x8048(%rbp)
    4556:      	xorl	%esi, %esi
    4558:      	xorl	%r11d, %r11d
    455b:      	xorl	%r9d, %r9d
    455e:      	jmp	0x4998 <split_bench::main+0x998>
    4563:      	movq	%rsi, %r11
    4566:      	imulq	%r8, %r11
    456a:      	movq	%rdx, %r9
    456d:      	subq	%r11, %r9
    4570:      	cmpq	%r9, %rdi
    4573:      	cmovbq	%rdi, %r9
    4577:      	movq	%r9, (%rsp,%r10,8)
    457b:      	leaq	-0x1(%r8), %r11
    457f:      	imulq	%rsi, %r11
    4583:      	subq	%r9, %rdx
    4586:      	movq	%rdx, %r9
    4589:      	subq	%r11, %r9
    458c:      	cmpq	%r9, %rdi
    458f:      	cmovbq	%rdi, %r9
    4593:      	movq	%r9, 0x8(%rsp,%r10,8)
    4598:      	leaq	-0x2(%r8), %r11
    459c:      	imulq	%rsi, %r11
    45a0:      	subq	%r9, %rdx
    45a3:      	movq	%rdx, %r9
    45a6:      	subq	%r11, %r9
    45a9:      	cmpq	%r9, %rdi
    45ac:      	cmovbq	%rdi, %r9
    45b0:      	movq	%r9, 0x10(%rsp,%r10,8)
    45b5:      	leaq	-0x3(%r8), %r11
    45b9:      	imulq	%rsi, %r11
    45bd:      	subq	%r9, %rdx
    45c0:      	movq	%rdx, %r9
    45c3:      	subq	%r11, %r9
    45c6:      	cmpq	%r9, %rdi
    45c9:      	cmovbq	%rdi, %r9
    45cd:      	movq	%r9, 0x18(%rsp,%r10,8)
    45d2:      	subq	%r9, %rdx
    45d5:      	addq	$0x4, %r10
    45d9:      	addq	$-0x4, %r8
    45dd:      	cmpq	$0x4, %r8
    45e1:      	ja	0x4563 <split_bench::main+0x563>
    45e3:      	movq	%rsi, %r11
    45e6:      	imulq	%r8, %r11
    45ea:      	movq	%rdx, %r9
    45ed:      	subq	%r11, %r9
    45f0:      	cmpq	%r9, %rdi
    45f3:      	cmovbq	%rdi, %r9
    45f7:      	movq	%r9, (%rsp,%r10,8)
    45fb:      	subq	%r9, %rdx
    45fe:      	incq	%r10
    4601:      	decq	%r8
    4604:      	jne	0x45e3 <split_bench::main+0x5e3>
    4606:      	jmp	0x497a <split_bench::main+0x97a>
    460b:      	xorl	%r8d, %r8d
    460e:      	cmpq	$0x1c, %rax
    4612:      	jb	0x4661 <split_bench::main+0x661>
    4614:      	leaq	-0x4(%rax), %r10
    4618:      	cmpq	%r10, %r8
    461b:      	jae	0x4661 <split_bench::main+0x661>
    461d:      	addq	(%rsp,%r8,8), %rbx
    4621:      	imulq	%r12, %rbx
    4625:      	rorxq	$0x25, %rbx, %r9
    462b:      	addq	0x8(%rsp,%r8,8), %r9
    4630:      	imulq	%r12, %r9
    4634:      	rorxq	$0x25, %r9, %r9
    463a:      	addq	0x10(%rsp,%r8,8), %r9
    463f:      	imulq	%r12, %r9
    4643:      	rorxq	$0x25, %r9, %r9
    4649:      	addq	0x18(%rsp,%r8,8), %r9
    464e:      	imulq	%r12, %r9
    4652:      	rorxq	$0x25, %r9, %rbx
    4658:      	addq	$0x4, %r8
    465c:      	cmpq	%r10, %r8
    465f:      	jb	0x461d <split_bench::main+0x61d>
    4661:      	addq	(%rsp,%r8,8), %rbx
    4665:      	imulq	%r12, %rbx
    4669:      	rorxq	$0x25, %rbx, %rbx
    466f:      	incq	%r8
    4672:      	cmpq	%rax, %r8
    4675:      	jb	0x4661 <split_bench::main+0x661>
    4677:      	jmp	0x49f7 <split_bench::main+0x9f7>
    467c:      	movq	%rsi, 0x8040(%rbp)
    4683:      	movq	%rcx, 0x8078(%rbp)
    468a:      	leaq	0x7f80(%rbp), %r13
    4691:      	leaq	0x7f60(%rbp), %rdi
    4698:      	movq	%r13, %rsi
    469b:      	movl	$0x8, %edx
    46a0:      	callq	0x6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    46a5:      	leaq	0x7f88(%rbp), %rcx
    46ac:      	movq	%rcx, 0x8058(%rbp)
    46b3:      	cmpb	$-0x1, %al
    46b6:      	movq	0x8040(%rbp), %rsi
    46bd:      	movq	0x8078(%rbp), %rcx
    46c4:      	movq	0x8048(%rbp), %rax
    46cb:      	je	0x4a72 <split_bench::main+0xa72>
    46d1:      	jmp	0x5483 <split_bench::main+0x1483>
    46d6:      	movq	%rsi, 0x8040(%rbp)
    46dd:      	movq	%rcx, 0x8078(%rbp)
    46e4:      	addq	$0x8, %r13
    46e8:      	leaq	(%rdx,%rdx), %r8
    46ec:      	cmpq	%rdx, %r8
    46ef:      	movq	$-0x1, %rax
    46f6:      	cmovbq	%rax, %r8
    46fa:      	cmpq	%r8, %r13
    46fd:      	cmovbq	%r8, %r13
    4701:      	cmpq	$0x8, %r13
    4705:      	movl	$0x8, %ecx
    470a:      	cmovbq	%rcx, %r13
    470e:      	movq	0x7f60(%rbp), %rsi
    4715:      	movq	%r13, %rcx
    4718:      	movl	$0x1, %r8d
    471e:      	movl	$0x1, %r9d
    4724:      	callq	0x66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    4729:      	movq	%rax, 0x7f60(%rbp)
    4730:      	movq	%r13, 0x7f68(%rbp)
    4737:      	movq	0x8040(%rbp), %rsi
    473e:      	movq	0x8078(%rbp), %rcx
    4745:      	movq	0x8048(%rbp), %rax
    474c:      	jmp	0x4a47 <split_bench::main+0xa47>
    4751:      	movq	%rsi, 0x8040(%rbp)
    4758:      	leaq	0x7f60(%rbp), %rdi
    475f:      	movq	0x8050(%rbp), %rsi
    4766:      	movl	$0x8, %edx
    476b:      	callq	0x6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    4770:      	cmpb	$-0x1, %al
    4773:      	movq	0x8040(%rbp), %rsi
    477a:      	movq	0x8048(%rbp), %rax
    4781:      	je	0x4adf <split_bench::main+0xadf>
    4787:      	jmp	0x5483 <split_bench::main+0x1483>
    478c:      	movq	%rsi, 0x8040(%rbp)
    4793:      	addq	$0x8, %r13
    4797:      	leaq	(%rdx,%rdx), %r8
    479b:      	cmpq	%rdx, %r8
    479e:      	movq	$-0x1, %rax
    47a5:      	cmovbq	%rax, %r8
    47a9:      	cmpq	%r8, %r13
    47ac:      	cmovbq	%r8, %r13
    47b0:      	movl	$0x8, %r8d
    47b6:      	cmpq	$0x8, %r13
    47ba:      	cmovbq	%r8, %r13
    47be:      	movq	0x7f60(%rbp), %rsi
    47c5:      	movq	0x8058(%rbp), %rdi
    47cc:      	movq	%r13, %rcx
    47cf:      	movl	$0x1, %r8d
    47d5:      	movl	$0x1, %r9d
    47db:      	callq	0x66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    47e0:      	movq	%rax, 0x7f60(%rbp)
    47e7:      	movq	%r13, 0x7f68(%rbp)
    47ee:      	movq	0x8040(%rbp), %rsi
    47f5:      	movq	0x8048(%rbp), %rax
    47fc:      	jmp	0x4abb <split_bench::main+0xabb>
    4801:      	leaq	0x7f60(%rbp), %rdi
    4808:      	movq	0x8050(%rbp), %rsi
    480f:      	movl	$0x8, %edx
    4814:      	callq	0x6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    4819:      	cmpb	$-0x1, %al
    481c:      	movq	0x8048(%rbp), %rax
    4823:      	je	0x4b45 <split_bench::main+0xb45>
    4829:      	jmp	0x5483 <split_bench::main+0x1483>
    482e:      	addq	$0x8, %r13
    4832:      	leaq	(%rdx,%rdx), %r8
    4836:      	cmpq	%rdx, %r8
    4839:      	movq	$-0x1, %rax
    4840:      	cmovbq	%rax, %r8
    4844:      	cmpq	%r8, %r13
    4847:      	cmovbq	%r8, %r13
    484b:      	movl	$0x8, %r8d
    4851:      	cmpq	$0x8, %r13
    4855:      	cmovbq	%r8, %r13
    4859:      	movq	0x7f60(%rbp), %rsi
    4860:      	movq	0x8058(%rbp), %rdi
    4867:      	movq	%r13, %rcx
    486a:      	movl	$0x1, %r8d
    4870:      	movl	$0x1, %r9d
    4876:      	callq	0x66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    487b:      	movq	%rax, 0x7f60(%rbp)
    4882:      	movq	%r13, 0x7f68(%rbp)
    4889:      	movq	0x8048(%rbp), %rax
    4890:      	jmp	0x4b21 <split_bench::main+0xb21>
    4895:      	xorl	%r13d, %r13d
    4898:      	movq	(%rsp,%r13,8), %r8
    489c:      	movq	%r8, 0x7f80(%rbp)
    48a3:      	movq	0x7f78(%rbp), %r8
    48aa:      	movq	0x7f70(%rbp), %r12
    48b1:      	cmpq	%r12, %r8
    48b4:      	jb	0x4b56 <split_bench::main+0xb56>
    48ba:      	subq	%r12, %r8
    48bd:      	cmpq	$0x8, %r8
    48c1:      	jbe	0x4b56 <split_bench::main+0xb56>
    48c7:      	movq	0x7f68(%rbp), %rdx
    48ce:      	movq	%rdx, %r8
    48d1:      	subq	%r12, %r8
    48d4:      	cmpq	$0x8, %r8
    48d8:      	jb	0x4b83 <split_bench::main+0xb83>
    48de:      	movq	0x7f70(%rbp), %r8
    48e5:      	movq	0x7f60(%rbp), %r10
    48ec:      	movq	0x7f80(%rbp), %r9
    48f3:      	movq	%r9, (%r8,%r10)
    48f7:      	addq	$0x8, %r8
    48fb:      	movq	%r8, 0x7f70(%rbp)
    4902:      	incq	%r13
    4905:      	cmpq	%rax, %r13
    4908:      	jb	0x4898 <split_bench::main+0x898>
    490a:      	movabsq	$-0x61c8864680b583eb, %r12 # imm = 0x9E3779B97F4A7C15
    4914:      	movq	0x8060(%rbp), %r8
    491b:      	incq	%r8
    491e:      	movq	%r8, 0x8060(%rbp)
    4925:      	cmpq	0x8080(%rbp), %r8
    492c:      	jae	0x4bea <split_bench::main+0xbea>
    4932:      	movq	0x8060(%rbp), %rax
    4939:      	leaq	(%rax,%rax,8), %r13
    493d:      	movq	0x8070(%rbp), %rcx
    4944:      	leaq	(%rcx,%r13,8), %rdi
    4948:      	callq	0xae60 <split_kernel::impl-SplitPlan::new>
    494d:      	cmpb	$0x1, %al
    4950:      	je	0x4520 <split_bench::main+0x520>
    4956:      	leaq	0x1(%r8), %rax
    495a:      	movq	%rax, 0x8048(%rbp)
    4961:      	cmpq	$0x1000, %rax           # imm = 0x1000
    4968:      	ja	0x5475 <split_bench::main+0x1475>
    496e:      	xorl	%r10d, %r10d
    4971:      	testq	%r8, %r8
    4974:      	jne	0x45dd <split_bench::main+0x5dd>
    497a:      	movq	%rdx, (%rsp,%r10,8)
    497e:      	movq	0x8070(%rbp), %rcx
    4985:      	movq	(%rcx,%r13,8), %rsi
    4989:      	movq	%rax, %rcx
    498c:      	movl	$0x1, %r11d
    4992:      	movl	$0x2, %r9d
    4998:      	addq	0x8060(%rbp), %rbx
    499f:      	imulq	%r12, %rbx
    49a3:      	rorxq	$0x25, %rbx, %r8
    49a9:      	orq	$0xd00, %r9             # imm = 0xD00
    49b0:      	addq	%r9, %r8
    49b3:      	imulq	%r12, %r8
    49b7:      	rorxq	$0x25, %r8, %r8
    49bd:      	addq	%r11, %r8
    49c0:      	imulq	%r12, %r8
    49c4:      	rorxq	$0x25, %r8, %r8
    49ca:      	addq	%rcx, %r8
    49cd:      	imulq	%r12, %r8
    49d1:      	rorxq	$0x25, %r8, %r8
    49d7:      	addq	%rsi, %r8
    49da:      	imulq	%r12, %r8
    49de:      	rorxq	$0x25, %r8, %r8
    49e4:      	imulq	%r12, %r8
    49e8:      	rorxq	$0x25, %r8, %rbx
    49ee:      	testq	%rax, %rax
    49f1:      	jne	0x460b <split_bench::main+0x60b>
    49f7:      	movq	%r11, 0x7f80(%rbp)
    49fe:      	movq	0x7f78(%rbp), %r8
    4a05:      	movq	0x7f70(%rbp), %r13
    4a0c:      	cmpq	%r13, %r8
    4a0f:      	jb	0x467c <split_bench::main+0x67c>
    4a15:      	subq	%r13, %r8
    4a18:      	cmpq	$0x8, %r8
    4a1c:      	jbe	0x467c <split_bench::main+0x67c>
    4a22:      	movq	0x7f68(%rbp), %rdx
    4a29:      	movq	%rdx, %r8
    4a2c:      	subq	%r13, %r8
    4a2f:      	leaq	0x7f88(%rbp), %rdi
    4a36:      	movq	%rdi, 0x8058(%rbp)
    4a3d:      	cmpq	$0x8, %r8
    4a41:      	jb	0x46d6 <split_bench::main+0x6d6>
    4a47:      	movq	0x7f70(%rbp), %r8
    4a4e:      	movq	0x7f60(%rbp), %r10
    4a55:      	movq	0x7f80(%rbp), %r9
    4a5c:      	movq	%r9, (%r8,%r10)
    4a60:      	addq	$0x8, %r8
    4a64:      	movq	%r8, 0x7f70(%rbp)
    4a6b:      	leaq	0x7f80(%rbp), %r13
    4a72:      	movq	%r13, 0x8050(%rbp)
    4a79:      	movq	%rcx, 0x7f80(%rbp)
    4a80:      	movq	0x7f78(%rbp), %r8
    4a87:      	movq	0x7f70(%rbp), %r13
    4a8e:      	cmpq	%r13, %r8
    4a91:      	jb	0x4751 <split_bench::main+0x751>
    4a97:      	subq	%r13, %r8
    4a9a:      	cmpq	$0x8, %r8
    4a9e:      	jbe	0x4751 <split_bench::main+0x751>
    4aa4:      	movq	0x7f68(%rbp), %rdx
    4aab:      	movq	%rdx, %r8
    4aae:      	subq	%r13, %r8
    4ab1:      	cmpq	$0x8, %r8
    4ab5:      	jb	0x478c <split_bench::main+0x78c>
    4abb:      	movq	0x7f70(%rbp), %r8
    4ac2:      	movq	0x7f60(%rbp), %r10
    4ac9:      	movq	0x7f80(%rbp), %r9
    4ad0:      	movq	%r9, (%r8,%r10)
    4ad4:      	addq	$0x8, %r8
    4ad8:      	movq	%r8, 0x7f70(%rbp)
    4adf:      	movq	%rsi, 0x7f80(%rbp)
    4ae6:      	movq	0x7f78(%rbp), %r8
    4aed:      	movq	0x7f70(%rbp), %r13
    4af4:      	cmpq	%r13, %r8
    4af7:      	jb	0x4801 <split_bench::main+0x801>
    4afd:      	subq	%r13, %r8
    4b00:      	cmpq	$0x8, %r8
    4b04:      	jbe	0x4801 <split_bench::main+0x801>
    4b0a:      	movq	0x7f68(%rbp), %rdx
    4b11:      	movq	%rdx, %r8
    4b14:      	subq	%r13, %r8
    4b17:      	cmpq	$0x8, %r8
    4b1b:      	jb	0x482e <split_bench::main+0x82e>
    4b21:      	movq	0x7f70(%rbp), %r8
    4b28:      	movq	0x7f60(%rbp), %r10
    4b2f:      	movq	0x7f80(%rbp), %r9
    4b36:      	movq	%r9, (%r8,%r10)
    4b3a:      	addq	$0x8, %r8
    4b3e:      	movq	%r8, 0x7f70(%rbp)
    4b45:      	testq	%rax, %rax
    4b48:      	je	0x4914 <split_bench::main+0x914>
    4b4e:      	xorl	%r13d, %r13d
    4b51:      	jmp	0x4898 <split_bench::main+0x898>
    4b56:      	leaq	0x7f60(%rbp), %rdi
    4b5d:      	movq	0x8050(%rbp), %rsi
    4b64:      	movl	$0x8, %edx
    4b69:      	callq	0x6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    4b6e:      	cmpb	$-0x1, %al
    4b71:      	movq	0x8048(%rbp), %rax
    4b78:      	je	0x4902 <split_bench::main+0x902>
    4b7e:      	jmp	0x5483 <split_bench::main+0x1483>
    4b83:      	addq	$0x8, %r12
    4b87:      	leaq	(%rdx,%rdx), %r8
    4b8b:      	cmpq	%rdx, %r8
    4b8e:      	movq	$-0x1, %rax
    4b95:      	cmovbq	%rax, %r8
    4b99:      	cmpq	%r8, %r12
    4b9c:      	cmovbq	%r8, %r12
    4ba0:      	movl	$0x8, %r8d
    4ba6:      	cmpq	$0x8, %r12
    4baa:      	cmovbq	%r8, %r12
    4bae:      	movq	0x7f60(%rbp), %rsi
    4bb5:      	movq	0x8058(%rbp), %rdi
    4bbc:      	movq	%r12, %rcx
    4bbf:      	movl	$0x1, %r8d
    4bc5:      	movl	$0x1, %r9d
    4bcb:      	callq	0x66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    4bd0:      	movq	%rax, 0x7f60(%rbp)
    4bd7:      	movq	%r12, 0x7f68(%rbp)
    4bde:      	movq	0x8048(%rbp), %rax
    4be5:      	jmp	0x48de <split_bench::main+0x8de>
    4bea:      	movq	0x8050(%rbp), %r13
    4bf1:      	movq	%rbx, 0x7f80(%rbp)
    4bf8:      	movq	0x7f78(%rbp), %r8
    4bff:      	movq	0x7f70(%rbp), %r9
    4c06:      	cmpq	%r9, %r8
    4c09:      	jb	0x4d86 <split_bench::main+0xd86>
    4c0f:      	subq	%r9, %r8
    4c12:      	cmpq	$0x8, %r8
    4c16:      	jbe	0x4d86 <split_bench::main+0xd86>
    4c1c:      	leaq	0x7f60(%rbp), %rdi
    4c23:      	movq	%r13, %rsi
    4c26:      	movl	$0x8, %edx
    4c2b:      	callq	0x6f10 <std::io::buf_writer::impl-BufWriter-W::gather#94315acf7edc8173>
    4c30:      	leaq	0x7f60(%rbp), %rdi
    4c37:      	callq	0x7110 <std::io::buf_writer::impl-BufWriter-W::write_pending#42f74f70c6b9e36a>
    4c3c:      	cmpb	$-0x1, %al
    4c3f:      	jne	0x5483 <split_bench::main+0x1483>
    4c45:      	leaq	0x7f60(%rbp), %rdi
    4c4c:      	callq	0xa290 <std::io::streams::impl-Write-for-Stdout::flush>
    4c51:      	cmpb	$-0x1, %al
    4c54:      	jne	0x5483 <split_bench::main+0x1483>
    4c5a:      	movq	0x7f60(%rbp), %r12
    4c61:      	movq	0x7f68(%rbp), %rbx
    4c68:      	movq	0x7f70(%rbp), %r8
    4c6f:      	movq	%r12, 0x7fa0(%rbp)
    4c76:      	movq	%r8, 0x7fa8(%rbp)
    4c7d:      	leaq	0x1d3fc(%rip), %rdx     # 0x22080
    4c84:      	leaq	0x7fa0(%rbp), %rsi
    4c8b:      	movq	%r13, %rdi
    4c8e:      	callq	0x6e40 <std::io::output::write_from#b3840133d674acc5>
    4c93:      	movq	%rdx, %r13
    4c96:      	cmpb	$-0x1, %al
    4c99:      	je	0x4cdf <split_bench::main+0xcdf>
    4c9b:      	cmpb	$0x3, %al
    4c9e:      	jb	0x4cdf <split_bench::main+0xcdf>
    4ca0:      	movq	$0x0, 0x18(%rdx)
    4ca8:      	movq	0x10(%rdx), %rdx
    4cac:      	testq	%rdx, %rdx
    4caf:      	je	0x4cc6 <split_bench::main+0xcc6>
    4cb1:      	movq	0x8(%r13), %rsi
    4cb5:      	movq	0x8068(%rbp), %rdi
    4cbc:      	movl	$0x1, %ecx
    4cc1:      	callq	0x117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4cc6:      	movq	0x8068(%rbp), %rdi
    4ccd:      	movq	%r13, %rsi
    4cd0:      	movl	$0x28, %edx
    4cd5:      	movl	$0x8, %ecx
    4cda:      	callq	0x117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4cdf:      	movq	0x8068(%rbp), %r13
    4ce6:      	testq	%rbx, %rbx
    4ce9:      	je	0x4cfe <split_bench::main+0xcfe>
    4ceb:      	movq	%r13, %rdi
    4cee:      	movq	%r12, %rsi
    4cf1:      	movq	%rbx, %rdx
    4cf4:      	movl	$0x1, %ecx
    4cf9:      	callq	0x117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4cfe:      	movq	0x8088(%rbp), %rax
    4d05:      	testq	%rax, %rax
    4d08:      	je	0x4d28 <split_bench::main+0xd28>
    4d0a:      	leaq	(%rax,%rax,8), %rdx
    4d0e:      	shlq	$0x3, %rdx
    4d12:      	je	0x4d28 <split_bench::main+0xd28>
    4d14:      	movq	%r13, %rdi
    4d17:      	movq	0x8070(%rbp), %rsi
    4d1e:      	movl	$0x8, %ecx
    4d23:      	callq	0x117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4d28:      	movq	$0x0, 0x7f10(%rbp)
    4d33:      	movq	0x7f08(%rbp), %rdx
    4d3a:      	testq	%rdx, %rdx
    4d3d:      	je	0x4d53 <split_bench::main+0xd53>
    4d3f:      	movq	0x7f00(%rbp), %rsi
    4d46:      	movq	%r13, %rdi
    4d49:      	movl	$0x1, %ecx
    4d4e:      	callq	0x117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4d53:      	movq	0x8090(%rbp), %rdi
    4d5a:      	callq	0x8420 <std::io::shared_stream::impl-Stream-2::stop_buffering>
    4d5f:      	xorl	%eax, %eax
    4d61:      	movq	0x80a8(%rbp), %r13
    4d68:      	movq	0x80b0(%rbp), %r12
    4d6f:      	movq	0x80b8(%rbp), %rbp
    4d76:      	movq	0x81c0(%rsp), %rbx
    4d7e:      	addq	$0x81c8, %rsp           # imm = 0x81C8
    4d85:      	retq
    4d86:      	leaq	0x7f60(%rbp), %rdi
    4d8d:      	movq	%r13, %rsi
    4d90:      	movl	$0x8, %edx
    4d95:      	callq	0x6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    4d9a:      	cmpb	$-0x1, %al
    4d9d:      	je	0x4c30 <split_bench::main+0xc30>
    4da3:      	jmp	0x5483 <split_bench::main+0x1483>
    4da8:      	shrq	$0x8, %rax
    4dac:      	movzbl	%al, %r8d
    4db0:      	cmpq	$0x8, %r8
    4db4:      	movl	$0x1d1a, %r9d           # imm = 0x1D1A
    4dba:      	movabsq	$0x1918170a09080701, %rax # imm = 0x1918170A09080701
    4dc4:      	cmovbq	%rax, %r9
    4dc8:      	shlq	$0x3, %r8
    4dcc:      	shrxq	%r8, %r9, %r8
    4dd1:      	movzbl	%r8b, %r11d
    4dd5:      	xorl	%eax, %eax
    4dd7:      	xorl	%r9d, %r9d
    4dda:      	xorl	%r10d, %r10d
    4ddd:      	xorl	%r13d, %r13d
    4de0:      	jmp	0x4f76 <split_bench::main+0xf76>
    4de5:      	movq	%rsi, %r11
    4de8:      	imulq	%r8, %r11
    4dec:      	movq	%rdx, %r9
    4def:      	subq	%r11, %r9
    4df2:      	cmpq	%r9, %rdi
    4df5:      	cmovbq	%rdi, %r9
    4df9:      	movq	%r9, (%rsp,%r10,8)
    4dfd:      	leaq	-0x1(%r8), %r11
    4e01:      	imulq	%rsi, %r11
    4e05:      	subq	%r9, %rdx
    4e08:      	movq	%rdx, %r9
    4e0b:      	subq	%r11, %r9
    4e0e:      	cmpq	%r9, %rdi
    4e11:      	cmovbq	%rdi, %r9
    4e15:      	movq	%r9, 0x8(%rsp,%r10,8)
    4e1a:      	leaq	-0x2(%r8), %r11
    4e1e:      	imulq	%rsi, %r11
    4e22:      	subq	%r9, %rdx
    4e25:      	movq	%rdx, %r9
    4e28:      	subq	%r11, %r9
    4e2b:      	cmpq	%r9, %rdi
    4e2e:      	cmovbq	%rdi, %r9
    4e32:      	movq	%r9, 0x10(%rsp,%r10,8)
    4e37:      	leaq	-0x3(%r8), %r11
    4e3b:      	imulq	%rsi, %r11
    4e3f:      	subq	%r9, %rdx
    4e42:      	movq	%rdx, %r9
    4e45:      	subq	%r11, %r9
    4e48:      	cmpq	%r9, %rdi
    4e4b:      	cmovbq	%rdi, %r9
    4e4f:      	movq	%r9, 0x18(%rsp,%r10,8)
    4e54:      	subq	%r9, %rdx
    4e57:      	addq	$0x4, %r10
    4e5b:      	addq	$-0x4, %r8
    4e5f:      	cmpq	$0x4, %r8
    4e63:      	ja	0x4de5 <split_bench::main+0xde5>
    4e65:      	movq	%rsi, %r11
    4e68:      	imulq	%r8, %r11
    4e6c:      	movq	%rdx, %r9
    4e6f:      	subq	%r11, %r9
    4e72:      	cmpq	%r9, %rdi
    4e75:      	cmovbq	%rdi, %r9
    4e79:      	movq	%r9, (%rsp,%r10,8)
    4e7d:      	subq	%r9, %rdx
    4e80:      	incq	%r10
    4e83:      	decq	%r8
    4e86:      	jne	0x4e65 <split_bench::main+0xe65>
    4e88:      	jmp	0x4f58 <split_bench::main+0xf58>
    4e8d:      	xorl	%r8d, %r8d
    4e90:      	cmpq	$0x1c, %rax
    4e94:      	jb	0x4ee3 <split_bench::main+0xee3>
    4e96:      	leaq	-0x4(%rax), %r10
    4e9a:      	cmpq	%r10, %r8
    4e9d:      	jae	0x4ee3 <split_bench::main+0xee3>
    4e9f:      	addq	(%rsp,%r8,8), %rbx
    4ea3:      	imulq	%r12, %rbx
    4ea7:      	rorxq	$0x25, %rbx, %r9
    4ead:      	addq	0x8(%rsp,%r8,8), %r9
    4eb2:      	imulq	%r12, %r9
    4eb6:      	rorxq	$0x25, %r9, %r9
    4ebc:      	addq	0x10(%rsp,%r8,8), %r9
    4ec1:      	imulq	%r12, %r9
    4ec5:      	rorxq	$0x25, %r9, %r9
    4ecb:      	addq	0x18(%rsp,%r8,8), %r9
    4ed0:      	imulq	%r12, %r9
    4ed4:      	rorxq	$0x25, %r9, %rbx
    4eda:      	addq	$0x4, %r8
    4ede:      	cmpq	%r10, %r8
    4ee1:      	jb	0x4e9f <split_bench::main+0xe9f>
    4ee3:      	addq	(%rsp,%r8,8), %rbx
    4ee7:      	imulq	%r12, %rbx
    4eeb:      	rorxq	$0x25, %rbx, %rbx
    4ef1:      	incq	%r8
    4ef4:      	cmpq	%rax, %r8
    4ef7:      	jb	0x4ee3 <split_bench::main+0xee3>
    4ef9:      	movq	%rbx, 0x7f58(%rbp)
    4f00:      	incq	%rcx
    4f03:      	cmpq	0x8080(%rbp), %rcx
    4f0a:      	jae	0x4fef <split_bench::main+0xfef>
    4f10:      	movq	%rcx, 0x8040(%rbp)
    4f17:      	movq	0x8040(%rbp), %rax
    4f1e:      	leaq	(%rax,%rax,8), %r13
    4f22:      	movq	0x8070(%rbp), %rcx
    4f29:      	leaq	(%rcx,%r13,8), %rdi
    4f2d:      	callq	0xae60 <split_kernel::impl-SplitPlan::new>
    4f32:      	cmpb	$0x1, %al
    4f35:      	je	0x4da8 <split_bench::main+0xda8>
    4f3b:      	leaq	0x1(%r8), %rax
    4f3f:      	cmpq	$0x1000, %rax           # imm = 0x1000
    4f46:      	ja	0x5475 <split_bench::main+0x1475>
    4f4c:      	xorl	%r10d, %r10d
    4f4f:      	testq	%r8, %r8
    4f52:      	jne	0x4e5f <split_bench::main+0xe5f>
    4f58:      	movq	%rdx, (%rsp,%r10,8)
    4f5c:      	movq	0x8070(%rbp), %rcx
    4f63:      	movq	(%rcx,%r13,8), %r9
    4f67:      	movq	%rax, %r11
    4f6a:      	movl	$0x1, %r10d
    4f70:      	movl	$0x2, %r13d
    4f76:      	movq	0x8040(%rbp), %rcx
    4f7d:      	addq	%rcx, %rbx
    4f80:      	imulq	%r12, %rbx
    4f84:      	rorxq	$0x25, %rbx, %r8
    4f8a:      	orq	$0xd00, %r13            # imm = 0xD00
    4f91:      	addq	%r13, %r8
    4f94:      	imulq	%r12, %r8
    4f98:      	rorxq	$0x25, %r8, %r8
    4f9e:      	addq	%r8, %r10
    4fa1:      	imulq	%r12, %r10
    4fa5:      	rorxq	$0x25, %r10, %r8
    4fab:      	addq	%r8, %r11
    4fae:      	imulq	%r12, %r11
    4fb2:      	rorxq	$0x25, %r11, %r8
    4fb8:      	addq	%r8, %r9
    4fbb:      	imulq	%r12, %r9
    4fbf:      	rorxq	$0x25, %r9, %r8
    4fc5:      	imulq	%r12, %r8
    4fc9:      	rorxq	$0x25, %r8, %rbx
    4fcf:      	testq	%rax, %rax
    4fd2:      	jne	0x4e8d <split_bench::main+0xe8d>
    4fd8:      	movq	%rbx, 0x7f58(%rbp)
    4fdf:      	incq	%rcx
    4fe2:      	cmpq	0x8080(%rbp), %rcx
    4fe9:      	jb	0x4f10 <split_bench::main+0xf10>
    4fef:      	vxorps	%xmm0, %xmm0, %xmm0
    4ff3:      	vmovups	%xmm0, 0x7f80(%rbp)
    4ffb:      	leaq	0x7f80(%rbp), %rsi
    5002:      	movl	$0x1, %edi
    5007:      	callq	0x18f40 <_clock_gettime>
    500c:      	testq	%rax, %rax
    500f:      	jne	0x5475 <split_bench::main+0x1475>
    5015:      	movq	0x7f80(%rbp), %rdi
    501c:      	movq	0x7f88(%rbp), %rsi
    5023:      	callq	0xaaf0 <std::time::clock::impl-Reading::decode>
    5028:      	movabsq	$-0x8000000000000000, %rcx # imm = 0x8000000000000000
    5032:      	addq	%rcx, %rax
    5035:      	movl	%edx, %r9d
    5038:      	movq	%r9, %rdx
    503b:      	movabsq	$0x44b82fa0a, %rbx      # imm = 0x44B82FA0A
    5045:      	mulxq	%rbx, %r13, %r13
    504a:      	leaq	(%rax,%r13), %r11
    504e:      	cmpq	%rax, %r11
    5051:      	movq	%r11, %r10
    5054:      	movq	$-0x1, %rsi
    505b:      	cmovbq	%rsi, %r10
    505f:      	movq	0x8050(%rbp), %r8
    5066:      	addq	%rcx, %r8
    5069:      	movq	%r8, 0x8050(%rbp)
    5070:      	movl	0x8060(%rbp), %edx
    5076:      	mulxq	%rbx, %rcx, %rcx
    507b:      	leaq	(%r8,%rcx), %rbx
    507f:      	cmpq	%r8, %rbx
    5082:      	movq	%rbx, %r8
    5085:      	cmovbq	%rsi, %r8
    5089:      	cmpq	%r8, %r10
    508c:      	jb	0x50ef <split_bench::main+0x10ef>
    508e:      	subq	%r8, %r10
    5091:      	imulq	$0x3b9aca00, %r13, %r8  # imm = 0x3B9ACA00
    5098:      	subq	%r8, %r9
    509b:      	leaq	-0x3b9aca00(%r9), %r8
    50a2:      	cmpq	$0x3b9aca00, %r9        # imm = 0x3B9ACA00
    50a9:      	cmovbq	%r9, %r8
    50ad:      	cmpq	%rax, %r11
    50b0:      	movl	$0x3b9ac9ff, %r11d      # imm = 0x3B9AC9FF
    50b6:      	cmovbq	%r11, %r8
    50ba:      	imulq	$0x3b9aca00, %rcx, %r9  # imm = 0x3B9ACA00
    50c1:      	subq	%r9, %rdx
    50c4:      	leaq	-0x3b9aca00(%rdx), %r9
    50cb:      	cmpq	$0x3b9aca00, %rdx       # imm = 0x3B9ACA00
    50d2:      	cmovbq	%rdx, %r9
    50d6:      	cmpq	0x8050(%rbp), %rbx
    50dd:      	cmovbq	%r11, %r9
    50e1:      	cmpl	%r9d, %r8d
    50e4:      	jae	0x50f7 <split_bench::main+0x10f7>
    50e6:      	testq	%r10, %r10
    50e9:      	jne	0x521f <split_bench::main+0x121f>
    50ef:      	xorl	%r8d, %r8d
    50f2:      	xorl	%r10d, %r10d
    50f5:      	jmp	0x50fa <split_bench::main+0x10fa>
    50f7:      	subl	%r9d, %r8d
    50fa:      	imulq	$0x3b9aca00, %r10, %r11 # imm = 0x3B9ACA00
    5101:      	movq	%r10, %rdx
    5104:      	movl	$0x3b9aca00, %eax       # imm = 0x3B9ACA00
    5109:      	mulxq	%rax, %r9, %r9
    510e:      	addq	%r11, %r8
    5111:      	adcq	$0x0, %r9
    5115:      	movq	%r8, 0x7f70(%rbp)
    511c:      	movq	%r9, 0x7f78(%rbp)
    5123:      	movw	$0xffff, 0x8012(%rbp)   # imm = 0xFFFF
    512c:      	leaq	-0x3023(%rip), %rsi     # 0x2110
    5133:      	leaq	0x7f80(%rbp), %rdi
    513a:      	xorl	%edx, %edx
    513c:      	callq	0x9db0 <std::fmt::printing::output::impl-Arguments::begin>
    5141:      	leaq	-0x3038(%rip), %rbx     # 0x2110
    5148:      	leaq	0x7f50(%rbp), %rsi
    514f:      	movq	%rax, %rdi
    5152:      	movq	%rbx, %rdx
    5155:      	movl	$0x1, %ecx
    515a:      	callq	0x7290 <std::fmt::printing::impl-Printer-2::display#f0ae9f4ee9232a26>
    515f:      	leaq	0x7f58(%rbp), %rsi
    5166:      	movq	%rax, %rdi
    5169:      	movq	%rbx, %rdx
    516c:      	movl	$0x1, %ecx
    5171:      	callq	0x7e70 <std::fmt::printing::impl-Printer-2::display#42fa22200d39c8f6>
    5176:      	leaq	-0x305d(%rip), %rdx     # 0x2120
    517d:      	leaq	0x7f70(%rbp), %rsi
    5184:      	movq	%rax, %rdi
    5187:      	movl	$0x1, %ecx
    518c:      	callq	0x7f50 <std::fmt::printing::impl-Printer-2::display#abf6e0eb27c0d9b6>
    5191:      	movq	%rax, %rdi
    5194:      	callq	0x8630 <std::fmt::printing::impl-Printer::print>
    5199:      	movq	0x7f50(%rbp), %r8
    51a0:      	incq	%r8
    51a3:      	movq	%r8, 0x7f50(%rbp)
    51aa:      	cmpq	0x8058(%rbp), %r8
    51b1:      	ja	0x5231 <split_bench::main+0x1231>
    51b3:      	movq	$0x0, 0x7f58(%rbp)
    51be:      	vxorps	%xmm0, %xmm0, %xmm0
    51c2:      	vmovups	%xmm0, 0x7f70(%rbp)
    51ca:      	leaq	0x7f70(%rbp), %rsi
    51d1:      	movl	$0x1, %edi
    51d6:      	vzeroupper
    51d9:      	callq	0x18f40 <_clock_gettime>
    51de:      	testq	%rax, %rax
    51e1:      	jne	0x5475 <split_bench::main+0x1475>
    51e7:      	movq	0x7f70(%rbp), %rdi
    51ee:      	movq	0x7f78(%rbp), %rsi
    51f5:      	callq	0xaaf0 <std::time::clock::impl-Reading::decode>
    51fa:      	movq	%rax, 0x8050(%rbp)
    5201:      	movq	%rdx, 0x8060(%rbp)
    5208:      	movq	$0x0, 0x8040(%rbp)
    5213:      	movq	0x7f58(%rbp), %rbx
    521a:      	jmp	0x4f17 <split_bench::main+0xf17>
    521f:      	decq	%r10
    5222:      	addq	$0x3b9aca00, %r8        # imm = 0x3B9ACA00
    5229:      	subl	%r9d, %r8d
    522c:      	jmp	0x50fa <split_bench::main+0x10fa>
    5231:      	movq	0x8088(%rbp), %rax
    5238:      	testq	%rax, %rax
    523b:      	je	0x525f <split_bench::main+0x125f>
    523d:      	leaq	(%rax,%rax,8), %rdx
    5241:      	shlq	$0x3, %rdx
    5245:      	je	0x525f <split_bench::main+0x125f>
    5247:      	movq	0x8068(%rbp), %rdi
    524e:      	movq	0x8070(%rbp), %rsi
    5255:      	movl	$0x8, %ecx
    525a:      	callq	0x117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    525f:      	movq	$0x0, 0x7f10(%rbp)
    526a:      	movq	0x7f08(%rbp), %rdx
    5271:      	testq	%rdx, %rdx
    5274:      	je	0x4d53 <split_bench::main+0xd53>
    527a:      	movq	0x7f00(%rbp), %rsi
    5281:      	movq	0x8068(%rbp), %rdi
    5288:      	jmp	0x4d49 <split_bench::main+0xd49>
    528d:      	movq	%r8, 0x8060(%rbp)
    5294:      	movq	%rdi, 0x8050(%rbp)
    529b:      	movq	%rdx, 0x8078(%rbp)
    52a2:      	movq	%rcx, 0x8048(%rbp)
    52a9:      	movq	%rax, 0x8098(%rbp)
    52b0:      	leaq	(%r10,%r10), %r9
    52b4:      	cmpq	$0x4, %r9
    52b8:      	movl	$0x4, %eax
    52bd:      	cmovbq	%rax, %r9
    52c1:      	leaq	0x7f60(%rbp), %rdi
    52c8:      	movq	%r11, %rsi
    52cb:      	movq	%r10, %rdx
    52ce:      	movq	%r9, %rcx
    52d1:      	movl	$0x48, %r8d
    52d7:      	movq	%r9, 0x8088(%rbp)
    52de:      	movl	$0x8, %r9d
    52e4:      	callq	0x66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    52e9:      	movq	%rax, %r11
    52ec:      	movq	0x8080(%rbp), %r10
    52f3:      	movq	0x8060(%rbp), %r8
    52fa:      	movq	0x8050(%rbp), %rdi
    5301:      	movq	0x8040(%rbp), %rsi
    5308:      	movq	0x8078(%rbp), %rdx
    530f:      	movq	0x8048(%rbp), %rcx
    5316:      	movq	0x8098(%rbp), %rax
    531d:      	jmp	0x4296 <split_bench::main+0x296>
    5322:      	cmpq	$0x40, %r10
    5326:      	jbe	0x539c <split_bench::main+0x139c>
    5328:      	cmpq	$0x80, %r10
    532f:      	jbe	0x53b0 <split_bench::main+0x13b0>
    5331:      	vmovups	%xmm1, (%r9)
    5336:      	vmovups	%xmm1, 0x10(%r9)
    533c:      	addq	$-0x80, %r10
    5340:      	movq	%r9, %r11
    5343:      	andl	$0x1f, %r11d
    5347:      	movl	$0x20, %r8d
    534d:      	subq	%r11, %r8
    5350:      	cmpq	%r10, %r8
    5353:      	jae	0x537c <split_bench::main+0x137c>
    5355:      	vmovups	%ymm0, (%r9,%r8)
    535b:      	vmovups	%ymm0, 0x20(%r9,%r8)
    5362:      	vmovups	%ymm0, 0x40(%r9,%r8)
    5369:      	vmovups	%ymm0, 0x60(%r9,%r8)
    5370:      	addq	$0x80, %r8
    5377:      	cmpq	%r10, %r8
    537a:      	jb	0x5355 <split_bench::main+0x1355>
    537c:      	vmovups	%ymm0, (%r9,%r10)
    5382:      	vmovups	%ymm0, 0x20(%r9,%r10)
    5389:      	vmovups	%ymm0, 0x40(%r9,%r10)
    5390:      	vmovups	%ymm0, 0x60(%r9,%r10)
    5397:      	jmp	0x43b2 <split_bench::main+0x3b2>
    539c:      	vmovups	%ymm0, (%r9)
    53a1:      	addq	$-0x20, %r10
    53a5:      	vmovups	%ymm0, (%r9,%r10)
    53ab:      	jmp	0x43b2 <split_bench::main+0x3b2>
    53b0:      	vmovups	%ymm0, (%r9)
    53b5:      	vmovups	%ymm0, 0x20(%r9)
    53bb:      	addq	$-0x40, %r10
    53bf:      	vmovups	%ymm0, (%r9,%r10)
    53c5:      	vmovups	%ymm0, 0x20(%r9,%r10)
    53cc:      	jmp	0x43b2 <split_bench::main+0x3b2>
    53d1:      	leaq	-0x3398(%rip), %rdi     # 0x2040
    53d8:      	movl	$0xc, %esi
    53dd:      	jmp	0x53eb <split_bench::main+0x13eb>
    53df:      	leaq	-0x3386(%rip), %rdi     # 0x2060
    53e6:      	movl	$0x9, %esi
    53eb:      	callq	0x54a0 <split_bench::reject>
    53f0:      	ud2
    53f2:      	leaq	-0x3389(%rip), %rdi     # 0x2070
    53f9:      	movl	$0x17, %esi
    53fe:      	jmp	0x53eb <split_bench::main+0x13eb>
    5400:      	leaq	-0x3377(%rip), %rdi     # 0x2090
    5407:      	movl	$0xf, %esi
    540c:      	jmp	0x53eb <split_bench::main+0x13eb>
    540e:      	leaq	-0x3375(%rip), %rdi     # 0x20a0
    5415:      	movl	$0xa, %esi
    541a:      	jmp	0x53eb <split_bench::main+0x13eb>
    541c:      	leaq	-0x3373(%rip), %rdi     # 0x20b0
    5423:      	jmp	0x53d8 <split_bench::main+0x13d8>
    5425:      	leaq	-0x336c(%rip), %rdi     # 0x20c0
    542c:      	jmp	0x5407 <split_bench::main+0x1407>
    542e:      	leaq	-0x3365(%rip), %rdi     # 0x20d0
    5435:      	jmp	0x53d8 <split_bench::main+0x13d8>
    5437:      	leaq	-0x335e(%rip), %rdi     # 0x20e0
    543e:      	jmp	0x5407 <split_bench::main+0x1407>
    5440:      	leaq	-0x3357(%rip), %rdi     # 0x20f0
    5447:      	movl	$0x13, %esi
    544c:      	jmp	0x53eb <split_bench::main+0x13eb>
    544e:      	leaq	-0x3425(%rip), %rdi     # 0x2030
    5455:      	movl	$0xe, %esi
    545a:      	jmp	0x53eb <split_bench::main+0x13eb>
    545c:      	testq	%rdx, %rdx
    545f:      	je	0x5475 <split_bench::main+0x1475>
    5461:      	movq	0x8068(%rbp), %rdi
    5468:      	movq	%rax, %rsi
    546b:      	movl	$0x1, %ecx
    5470:      	callq	0x117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    5475:      	callq	0x18e70 <_panic>
    547a:      	ud2
    547c:      	callq	0xab20 <alloc::alloc::out_of_memory>
    5481:      	ud2
    5483:      	leaq	-0x2f3a(%rip), %rdi     # 0x2550
    548a:      	movl	$0x2b, %esi
    548f:      	xorl	%edx, %edx
    5491:      	xorl	%ecx, %ecx
    5493:      	callq	0x14be0 <core::panicking::abort>
    5498:      	ud2
    549a:      	int3
    549b:      	int3
    549c:      	int3
    549d:      	int3
    549e:      	int3
    549f:      	int3
