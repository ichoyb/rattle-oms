0000000000004000 <split_bench::main>:
    4000:	lea    -0x81d0(%rsp),%rax
    4008:	cmp    %r15,%rax
    400b:	jl     188b0 <_overflow>
    4011:	sub    $0x81c8,%rsp
    4018:	mov    %rbx,0x81c0(%rsp)
    4020:	mov    %rbp,0x81b8(%rsp)
    4028:	mov    %r12,0x81b0(%rsp)
    4030:	mov    %r13,0x81a8(%rsp)
    4038:	lea    0x100(%rsp),%rbp
    4040:	lea    0x1e059(%rip),%rbx        # 220a0 <std::io::shared_stream::OUTPUT>
    4047:	lea    0x434(%rbx),%rdi
    404e:	mov    $0x1,%esi
    4053:	mov    %esi,(%rdi)
    4055:	movq   $0x10,0x7f00(%rbp)
    4060:	vxorps %xmm0,%xmm0,%xmm0
    4064:	vmovups %xmm0,0x7f08(%rbp)
    406c:	lea    0x7f58(%rbp),%rdi
    4073:	lea    0x7f00(%rbp),%rsi
    407a:	call   94a0 <std::io::input::impl-Read-for-Stdin::read_to_end>
    407f:	cmp    $0xff,%al
    4082:	jne    5483 <split_bench::main+0x1483>
    4088:	mov    0x7f10(%rbp),%rsi
    408f:	mov    %rsi,0x8040(%rbp)
    4096:	cmp    $0x20,%rsi
    409a:	jb     53d1 <split_bench::main+0x13d1>
    40a0:	mov    0x7f00(%rbp),%r12
    40a7:	lea    0x1dfb2(%rip),%rax        # 22060 <rattle_remainder+0xac0>
    40ae:	mov    (%rax),%rax
    40b1:	mov    (%rax),%rax
    40b4:	cmp    %rax,(%r12)
    40b8:	jne    53df <split_bench::main+0x13df>
    40be:	cmpb   $0x2,0x8(%r12)
    40c4:	jne    53f2 <split_bench::main+0x13f2>
    40ca:	cmpb   $0x0,0x9(%r12)
    40d0:	jne    5400 <split_bench::main+0x1400>
    40d6:	cmpb   $0x0,0xa(%r12)
    40dc:	jne    5400 <split_bench::main+0x1400>
    40e2:	cmpb   $0x0,0xb(%r12)
    40e8:	jne    5400 <split_bench::main+0x1400>
    40ee:	mov    %rbx,0x8090(%rbp)
    40f5:	lea    -0x20(%rsi),%rbx
    40f9:	test   $0x3f,%bl
    40fc:	jne    540e <split_bench::main+0x140e>
    4102:	shr    $0x6,%rbx
    4106:	mov    %r12,%rdi
    4109:	mov    $0x14,%edx
    410e:	call   66a0 <split_bench::word>
    4113:	cmp    %rbx,%rax
    4116:	jne    540e <split_bench::main+0x140e>
    411c:	test   %rbx,%rbx
    411f:	je     541c <split_bench::main+0x141c>
    4125:	movabs $0x1c71c71c71c71c7,%rax
    412f:	cmp    %rax,%rbx
    4132:	ja     547c <split_bench::main+0x147c>
    4138:	lea    (%rbx,%rbx,8),%rsi
    413c:	shl    $0x3,%rsi
    4140:	lea    -0x1cd7(%rip),%r13        # 2470 <_table_built_in-0x940>
    4147:	mov    %r13,%rdi
    414a:	mov    $0x8,%edx
    414f:	call   b000 <heap::alloc::impl-Allocator-for-Heap::allocate>
    4154:	mov    %rdx,%r11
    4157:	cmp    $0x1,%rax
    415b:	je     547c <split_bench::main+0x147c>
    4161:	mov    %r13,0x8068(%rbp)
    4168:	xor    %r13d,%r13d
    416b:	mov    %rbx,0x8088(%rbp)
    4172:	xor    %r10d,%r10d
    4175:	mov    %r13,0x8080(%rbp)
    417c:	mov    %rbx,0x8058(%rbp)
    4183:	mov    0x8040(%rbp),%rsi
    418a:	lea    0x0(,%r10,8),%rbx
    4192:	cmpb   $0xd,0x20(%r12,%rbx,8)
    4198:	jne    5425 <split_bench::main+0x1425>
    419e:	cmpb   $0x1,0x21(%r12,%rbx,8)
    41a4:	ja     542e <split_bench::main+0x142e>
    41aa:	cmpb   $0x1,0x22(%r12,%rbx,8)
    41b0:	ja     542e <split_bench::main+0x142e>
    41b6:	cmpb   $0x2,0x23(%r12,%rbx,8)
    41bc:	ja     542e <split_bench::main+0x142e>
    41c2:	cmpb   $0x0,0x26(%r12,%rbx,8)
    41c8:	jne    5437 <split_bench::main+0x1437>
    41ce:	cmpb   $0x0,0x27(%r12,%rbx,8)
    41d4:	jne    5437 <split_bench::main+0x1437>
    41da:	mov    %r10,%r8
    41dd:	shl    $0x6,%r8
    41e1:	lea    0x30(%r8),%r9
    41e5:	cmp    %rsi,%r9
    41e8:	ja     544e <split_bench::main+0x144e>
    41ee:	mov    %rsi,%r10
    41f1:	sub    %r9,%r10
    41f4:	cmp    $0x8,%r10
    41f8:	jb     544e <split_bench::main+0x144e>
    41fe:	movq   $0x0,0x7f60(%rbp)
    4209:	mov    0x30(%r12,%rbx,8),%rcx
    420e:	cmp    %r13,%rcx
    4211:	jb     5440 <split_bench::main+0x1440>
    4217:	lea    0x48(%r8),%r9
    421b:	cmp    %rsi,%r9
    421e:	ja     544e <split_bench::main+0x144e>
    4224:	mov    %rsi,%r10
    4227:	sub    %r9,%r10
    422a:	cmp    $0x8,%r10
    422e:	jb     544e <split_bench::main+0x144e>
    4234:	movq   $0x0,0x7f60(%rbp)
    423f:	add    $0x50,%r8
    4243:	cmp    %rsi,%r8
    4246:	ja     544e <split_bench::main+0x144e>
    424c:	mov    %rsi,%r9
    424f:	sub    %r8,%r9
    4252:	cmp    $0x8,%r9
    4256:	jb     544e <split_bench::main+0x144e>
    425c:	mov    0x8080(%rbp),%r10
    4263:	mov    0x48(%r12,%rbx,8),%rax
    4268:	mov    0x38(%r12,%rbx,8),%rdx
    426d:	movq   $0x0,0x7f60(%rbp)
    4278:	mov    0x50(%r12,%rbx,8),%rdi
    427d:	movzbl 0x25(%r12,%rbx,8),%r13d
    4283:	movzbl 0x23(%r12,%rbx,8),%r8d
    4289:	cmp    0x8088(%rbp),%r10
    4290:	je     528d <split_bench::main+0x128d>
    4296:	shl    $0x8,%r13
    429a:	cmp    $0x2,%r8b
    429e:	mov    $0x0,%r8d
    42a4:	sete   %r8b
    42a8:	shl    $0x10,%r8
    42ac:	or     %r8,%r13
    42af:	add    %r10,%rbx
    42b2:	mov    %rdx,(%r11,%rbx,8)
    42b6:	movq   $0x1,0x8(%r11,%rbx,8)
    42bf:	movq   $0x1,0x10(%r11,%rbx,8)
    42c8:	movq   $0x1,0x18(%r11,%rbx,8)
    42d1:	movq   $0x3e8,0x20(%r11,%rbx,8)
    42da:	test   %rax,%rax
    42dd:	mov    $0x0,%r8d
    42e3:	setne  %r8b
    42e7:	mov    %r8,0x28(%r11,%rbx,8)
    42ec:	mov    %rax,0x30(%r11,%rbx,8)
    42f1:	mov    %rdi,0x38(%r11,%rbx,8)
    42f6:	mov    %r13,0x40(%r11,%rbx,8)
    42fb:	inc    %r10
    42fe:	mov    %r10,0x8080(%rbp)
    4305:	mov    %rcx,%r13
    4308:	cmp    0x8058(%rbp),%r10
    430f:	jb     418a <split_bench::main+0x18a>
    4315:	mov    %r11,0x8070(%rbp)
    431c:	lea    0x1003b88d(%rip),%r8        # 1003fbb0 <_input_bounds>
    4323:	mov    (%r8),%r11
    4326:	mov    0x8(%r8),%r9
    432a:	sub    %r11,%r9
    432d:	mov    0x18(%r8),%r10
    4331:	mov    0x20(%r8),%r8
    4335:	sub    %r10,%r8
    4338:	shr    $0x3,%r8
    433c:	dec    %r8
    433f:	mov    %r11,0x7f20(%rbp)
    4346:	mov    %r9,0x7f28(%rbp)
    434d:	mov    %r10,0x7f30(%rbp)
    4354:	mov    %r8,0x7f38(%rbp)
    435b:	movq   $0x0,0x7f40(%rbp)
    4366:	lea    0x7f20(%rbp),%rdi
    436d:	mov    $0x1,%esi
    4372:	call   67d0 <core::iter::iterator::Iterator::nth#e2750f2fadae9400>
    4377:	mov    %rax,%rbx
    437a:	mov    %rdx,%r13
    437d:	test   %rax,%rax
    4380:	jne    43dc <split_bench::main+0x3dc>
    4382:	xor    %r12d,%r12d
    4385:	xor    %r8d,%r8d
    4388:	mov    $0x1000,%r9d
    438e:	mov    %r9,%r10
    4391:	sub    %r8,%r10
    4394:	cmp    $0x2,%r10
    4398:	jae    4463 <split_bench::main+0x463>
    439e:	movq   $0x0,(%rsp,%r8,8)
    43a6:	inc    %r8
    43a9:	cmp    $0x1000,%r8
    43b0:	jb     439e <split_bench::main+0x39e>
    43b2:	test   %r12,%r12
    43b5:	je     44b9 <split_bench::main+0x4b9>
    43bb:	mov    %r12,0x8058(%rbp)
    43c2:	movq   $0x0,0x7f50(%rbp)
    43cd:	movabs $0x9e3779b97f4a7c15,%r12
    43d7:	jmp    51b3 <split_bench::main+0x11b3>
    43dc:	mov    %rbx,%rdi
    43df:	mov    %rcx,%rsi
    43e2:	call   15eb0 <core::str::parse::impl-FromStr-for-usize::from_str>
    43e7:	mov    %rdx,%r12
    43ea:	cmp    $0x1,%al
    43ed:	je     5483 <split_bench::main+0x1483>
    43f3:	lea    -0x1(%rdx),%r8
    43f7:	cmp    $0x270f,%r8
    43fe:	ja     5475 <split_bench::main+0x1475>
    4404:	mov    0x7f40(%rbp),%rsi
    440b:	test   %rsi,%rsi
    440e:	je     4429 <split_bench::main+0x429>
    4410:	movq   $0x0,0x7f40(%rbp)
    441b:	lea    0x7f20(%rbp),%rdi
    4422:	call   67d0 <core::iter::iterator::Iterator::nth#e2750f2fadae9400>
    4427:	jmp    4435 <split_bench::main+0x435>
    4429:	lea    0x7f20(%rbp),%rdi
    4430:	call   80b0 <std::env::impl-Iterator-for-Args::next>
    4435:	test   %rax,%rax
    4438:	jne    545c <split_bench::main+0x145c>
    443e:	test   %r13,%r13
    4441:	je     4385 <split_bench::main+0x385>
    4447:	mov    0x8068(%rbp),%rdi
    444e:	mov    %rbx,%rsi
    4451:	mov    %r13,%rdx
    4454:	mov    $0x1,%ecx
    4459:	call   117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    445e:	jmp    4385 <split_bench::main+0x385>
    4463:	cmp    %r9,%r8
    4466:	jae    439e <split_bench::main+0x39e>
    446c:	lea    (%rsp,%r8,8),%r9
    4470:	shl    $0x3,%r10
    4474:	xor    %r8d,%r8d
    4477:	and    $0xff,%r8d
    447e:	movabs $0x101010101010101,%r11
    4488:	imul   %r11,%r8
    448c:	vmovq  %r8,%xmm0
    4491:	vpshufd $0x44,%xmm0,%xmm1
    4496:	vpbroadcastq %xmm0,%ymm0
    449b:	cmp    $0x20,%r10
    449f:	ja     5322 <split_bench::main+0x1322>
    44a5:	vmovups %xmm1,(%r9)
    44aa:	add    $0xfffffffffffffff0,%r10
    44ae:	vmovups %xmm1,(%r9,%r10,1)
    44b4:	jmp    43b2 <split_bench::main+0x3b2>
    44b9:	mov    0x8068(%rbp),%rdi
    44c0:	mov    $0x2000,%esi
    44c5:	mov    $0x1,%edx
    44ca:	vzeroupper
    44cd:	call   b000 <heap::alloc::impl-Allocator-for-Heap::allocate>
    44d2:	cmp    $0x1,%rax
    44d6:	je     547c <split_bench::main+0x147c>
    44dc:	mov    %rdx,0x7f60(%rbp)
    44e3:	movq   $0x2000,0x7f68(%rbp)
    44ee:	movq   $0x0,0x7f70(%rbp)
    44f9:	movq   $0x2000,0x7f78(%rbp)
    4504:	movabs $0x9e3779b97f4a7c15,%r12
    450e:	movq   $0x0,0x8060(%rbp)
    4519:	xor    %ebx,%ebx
    451b:	jmp    4932 <split_bench::main+0x932>
    4520:	shr    $0x8,%rax
    4524:	movzbl %al,%r8d
    4528:	cmp    $0x8,%r8
    452c:	mov    $0x1d1a,%r9d
    4532:	movabs $0x1918170a09080701,%rax
    453c:	cmovb  %rax,%r9
    4540:	shl    $0x3,%r8
    4544:	shrx   %r8,%r9,%r8
    4549:	movzbl %r8b,%ecx
    454d:	xor    %eax,%eax
    454f:	mov    %rax,0x8048(%rbp)
    4556:	xor    %esi,%esi
    4558:	xor    %r11d,%r11d
    455b:	xor    %r9d,%r9d
    455e:	jmp    4998 <split_bench::main+0x998>
    4563:	mov    %rsi,%r11
    4566:	imul   %r8,%r11
    456a:	mov    %rdx,%r9
    456d:	sub    %r11,%r9
    4570:	cmp    %r9,%rdi
    4573:	cmovb  %rdi,%r9
    4577:	mov    %r9,(%rsp,%r10,8)
    457b:	lea    -0x1(%r8),%r11
    457f:	imul   %rsi,%r11
    4583:	sub    %r9,%rdx
    4586:	mov    %rdx,%r9
    4589:	sub    %r11,%r9
    458c:	cmp    %r9,%rdi
    458f:	cmovb  %rdi,%r9
    4593:	mov    %r9,0x8(%rsp,%r10,8)
    4598:	lea    -0x2(%r8),%r11
    459c:	imul   %rsi,%r11
    45a0:	sub    %r9,%rdx
    45a3:	mov    %rdx,%r9
    45a6:	sub    %r11,%r9
    45a9:	cmp    %r9,%rdi
    45ac:	cmovb  %rdi,%r9
    45b0:	mov    %r9,0x10(%rsp,%r10,8)
    45b5:	lea    -0x3(%r8),%r11
    45b9:	imul   %rsi,%r11
    45bd:	sub    %r9,%rdx
    45c0:	mov    %rdx,%r9
    45c3:	sub    %r11,%r9
    45c6:	cmp    %r9,%rdi
    45c9:	cmovb  %rdi,%r9
    45cd:	mov    %r9,0x18(%rsp,%r10,8)
    45d2:	sub    %r9,%rdx
    45d5:	add    $0x4,%r10
    45d9:	add    $0xfffffffffffffffc,%r8
    45dd:	cmp    $0x4,%r8
    45e1:	ja     4563 <split_bench::main+0x563>
    45e3:	mov    %rsi,%r11
    45e6:	imul   %r8,%r11
    45ea:	mov    %rdx,%r9
    45ed:	sub    %r11,%r9
    45f0:	cmp    %r9,%rdi
    45f3:	cmovb  %rdi,%r9
    45f7:	mov    %r9,(%rsp,%r10,8)
    45fb:	sub    %r9,%rdx
    45fe:	inc    %r10
    4601:	dec    %r8
    4604:	jne    45e3 <split_bench::main+0x5e3>
    4606:	jmp    497a <split_bench::main+0x97a>
    460b:	xor    %r8d,%r8d
    460e:	cmp    $0x1c,%rax
    4612:	jb     4661 <split_bench::main+0x661>
    4614:	lea    -0x4(%rax),%r10
    4618:	cmp    %r10,%r8
    461b:	jae    4661 <split_bench::main+0x661>
    461d:	add    (%rsp,%r8,8),%rbx
    4621:	imul   %r12,%rbx
    4625:	rorx   $0x25,%rbx,%r9
    462b:	add    0x8(%rsp,%r8,8),%r9
    4630:	imul   %r12,%r9
    4634:	rorx   $0x25,%r9,%r9
    463a:	add    0x10(%rsp,%r8,8),%r9
    463f:	imul   %r12,%r9
    4643:	rorx   $0x25,%r9,%r9
    4649:	add    0x18(%rsp,%r8,8),%r9
    464e:	imul   %r12,%r9
    4652:	rorx   $0x25,%r9,%rbx
    4658:	add    $0x4,%r8
    465c:	cmp    %r10,%r8
    465f:	jb     461d <split_bench::main+0x61d>
    4661:	add    (%rsp,%r8,8),%rbx
    4665:	imul   %r12,%rbx
    4669:	rorx   $0x25,%rbx,%rbx
    466f:	inc    %r8
    4672:	cmp    %rax,%r8
    4675:	jb     4661 <split_bench::main+0x661>
    4677:	jmp    49f7 <split_bench::main+0x9f7>
    467c:	mov    %rsi,0x8040(%rbp)
    4683:	mov    %rcx,0x8078(%rbp)
    468a:	lea    0x7f80(%rbp),%r13
    4691:	lea    0x7f60(%rbp),%rdi
    4698:	mov    %r13,%rsi
    469b:	mov    $0x8,%edx
    46a0:	call   6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    46a5:	lea    0x7f88(%rbp),%rcx
    46ac:	mov    %rcx,0x8058(%rbp)
    46b3:	cmp    $0xff,%al
    46b6:	mov    0x8040(%rbp),%rsi
    46bd:	mov    0x8078(%rbp),%rcx
    46c4:	mov    0x8048(%rbp),%rax
    46cb:	je     4a72 <split_bench::main+0xa72>
    46d1:	jmp    5483 <split_bench::main+0x1483>
    46d6:	mov    %rsi,0x8040(%rbp)
    46dd:	mov    %rcx,0x8078(%rbp)
    46e4:	add    $0x8,%r13
    46e8:	lea    (%rdx,%rdx,1),%r8
    46ec:	cmp    %rdx,%r8
    46ef:	mov    $0xffffffffffffffff,%rax
    46f6:	cmovb  %rax,%r8
    46fa:	cmp    %r8,%r13
    46fd:	cmovb  %r8,%r13
    4701:	cmp    $0x8,%r13
    4705:	mov    $0x8,%ecx
    470a:	cmovb  %rcx,%r13
    470e:	mov    0x7f60(%rbp),%rsi
    4715:	mov    %r13,%rcx
    4718:	mov    $0x1,%r8d
    471e:	mov    $0x1,%r9d
    4724:	call   66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    4729:	mov    %rax,0x7f60(%rbp)
    4730:	mov    %r13,0x7f68(%rbp)
    4737:	mov    0x8040(%rbp),%rsi
    473e:	mov    0x8078(%rbp),%rcx
    4745:	mov    0x8048(%rbp),%rax
    474c:	jmp    4a47 <split_bench::main+0xa47>
    4751:	mov    %rsi,0x8040(%rbp)
    4758:	lea    0x7f60(%rbp),%rdi
    475f:	mov    0x8050(%rbp),%rsi
    4766:	mov    $0x8,%edx
    476b:	call   6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    4770:	cmp    $0xff,%al
    4773:	mov    0x8040(%rbp),%rsi
    477a:	mov    0x8048(%rbp),%rax
    4781:	je     4adf <split_bench::main+0xadf>
    4787:	jmp    5483 <split_bench::main+0x1483>
    478c:	mov    %rsi,0x8040(%rbp)
    4793:	add    $0x8,%r13
    4797:	lea    (%rdx,%rdx,1),%r8
    479b:	cmp    %rdx,%r8
    479e:	mov    $0xffffffffffffffff,%rax
    47a5:	cmovb  %rax,%r8
    47a9:	cmp    %r8,%r13
    47ac:	cmovb  %r8,%r13
    47b0:	mov    $0x8,%r8d
    47b6:	cmp    $0x8,%r13
    47ba:	cmovb  %r8,%r13
    47be:	mov    0x7f60(%rbp),%rsi
    47c5:	mov    0x8058(%rbp),%rdi
    47cc:	mov    %r13,%rcx
    47cf:	mov    $0x1,%r8d
    47d5:	mov    $0x1,%r9d
    47db:	call   66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    47e0:	mov    %rax,0x7f60(%rbp)
    47e7:	mov    %r13,0x7f68(%rbp)
    47ee:	mov    0x8040(%rbp),%rsi
    47f5:	mov    0x8048(%rbp),%rax
    47fc:	jmp    4abb <split_bench::main+0xabb>
    4801:	lea    0x7f60(%rbp),%rdi
    4808:	mov    0x8050(%rbp),%rsi
    480f:	mov    $0x8,%edx
    4814:	call   6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    4819:	cmp    $0xff,%al
    481c:	mov    0x8048(%rbp),%rax
    4823:	je     4b45 <split_bench::main+0xb45>
    4829:	jmp    5483 <split_bench::main+0x1483>
    482e:	add    $0x8,%r13
    4832:	lea    (%rdx,%rdx,1),%r8
    4836:	cmp    %rdx,%r8
    4839:	mov    $0xffffffffffffffff,%rax
    4840:	cmovb  %rax,%r8
    4844:	cmp    %r8,%r13
    4847:	cmovb  %r8,%r13
    484b:	mov    $0x8,%r8d
    4851:	cmp    $0x8,%r13
    4855:	cmovb  %r8,%r13
    4859:	mov    0x7f60(%rbp),%rsi
    4860:	mov    0x8058(%rbp),%rdi
    4867:	mov    %r13,%rcx
    486a:	mov    $0x1,%r8d
    4870:	mov    $0x1,%r9d
    4876:	call   66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    487b:	mov    %rax,0x7f60(%rbp)
    4882:	mov    %r13,0x7f68(%rbp)
    4889:	mov    0x8048(%rbp),%rax
    4890:	jmp    4b21 <split_bench::main+0xb21>
    4895:	xor    %r13d,%r13d
    4898:	mov    (%rsp,%r13,8),%r8
    489c:	mov    %r8,0x7f80(%rbp)
    48a3:	mov    0x7f78(%rbp),%r8
    48aa:	mov    0x7f70(%rbp),%r12
    48b1:	cmp    %r12,%r8
    48b4:	jb     4b56 <split_bench::main+0xb56>
    48ba:	sub    %r12,%r8
    48bd:	cmp    $0x8,%r8
    48c1:	jbe    4b56 <split_bench::main+0xb56>
    48c7:	mov    0x7f68(%rbp),%rdx
    48ce:	mov    %rdx,%r8
    48d1:	sub    %r12,%r8
    48d4:	cmp    $0x8,%r8
    48d8:	jb     4b83 <split_bench::main+0xb83>
    48de:	mov    0x7f70(%rbp),%r8
    48e5:	mov    0x7f60(%rbp),%r10
    48ec:	mov    0x7f80(%rbp),%r9
    48f3:	mov    %r9,(%r8,%r10,1)
    48f7:	add    $0x8,%r8
    48fb:	mov    %r8,0x7f70(%rbp)
    4902:	inc    %r13
    4905:	cmp    %rax,%r13
    4908:	jb     4898 <split_bench::main+0x898>
    490a:	movabs $0x9e3779b97f4a7c15,%r12
    4914:	mov    0x8060(%rbp),%r8
    491b:	inc    %r8
    491e:	mov    %r8,0x8060(%rbp)
    4925:	cmp    0x8080(%rbp),%r8
    492c:	jae    4bea <split_bench::main+0xbea>
    4932:	mov    0x8060(%rbp),%rax
    4939:	lea    (%rax,%rax,8),%r13
    493d:	mov    0x8070(%rbp),%rcx
    4944:	lea    (%rcx,%r13,8),%rdi
    4948:	call   ae60 <split_kernel::impl-SplitPlan::new>
    494d:	cmp    $0x1,%al
    4950:	je     4520 <split_bench::main+0x520>
    4956:	lea    0x1(%r8),%rax
    495a:	mov    %rax,0x8048(%rbp)
    4961:	cmp    $0x1000,%rax
    4968:	ja     5475 <split_bench::main+0x1475>
    496e:	xor    %r10d,%r10d
    4971:	test   %r8,%r8
    4974:	jne    45dd <split_bench::main+0x5dd>
    497a:	mov    %rdx,(%rsp,%r10,8)
    497e:	mov    0x8070(%rbp),%rcx
    4985:	mov    (%rcx,%r13,8),%rsi
    4989:	mov    %rax,%rcx
    498c:	mov    $0x1,%r11d
    4992:	mov    $0x2,%r9d
    4998:	add    0x8060(%rbp),%rbx
    499f:	imul   %r12,%rbx
    49a3:	rorx   $0x25,%rbx,%r8
    49a9:	or     $0xd00,%r9
    49b0:	add    %r9,%r8
    49b3:	imul   %r12,%r8
    49b7:	rorx   $0x25,%r8,%r8
    49bd:	add    %r11,%r8
    49c0:	imul   %r12,%r8
    49c4:	rorx   $0x25,%r8,%r8
    49ca:	add    %rcx,%r8
    49cd:	imul   %r12,%r8
    49d1:	rorx   $0x25,%r8,%r8
    49d7:	add    %rsi,%r8
    49da:	imul   %r12,%r8
    49de:	rorx   $0x25,%r8,%r8
    49e4:	imul   %r12,%r8
    49e8:	rorx   $0x25,%r8,%rbx
    49ee:	test   %rax,%rax
    49f1:	jne    460b <split_bench::main+0x60b>
    49f7:	mov    %r11,0x7f80(%rbp)
    49fe:	mov    0x7f78(%rbp),%r8
    4a05:	mov    0x7f70(%rbp),%r13
    4a0c:	cmp    %r13,%r8
    4a0f:	jb     467c <split_bench::main+0x67c>
    4a15:	sub    %r13,%r8
    4a18:	cmp    $0x8,%r8
    4a1c:	jbe    467c <split_bench::main+0x67c>
    4a22:	mov    0x7f68(%rbp),%rdx
    4a29:	mov    %rdx,%r8
    4a2c:	sub    %r13,%r8
    4a2f:	lea    0x7f88(%rbp),%rdi
    4a36:	mov    %rdi,0x8058(%rbp)
    4a3d:	cmp    $0x8,%r8
    4a41:	jb     46d6 <split_bench::main+0x6d6>
    4a47:	mov    0x7f70(%rbp),%r8
    4a4e:	mov    0x7f60(%rbp),%r10
    4a55:	mov    0x7f80(%rbp),%r9
    4a5c:	mov    %r9,(%r8,%r10,1)
    4a60:	add    $0x8,%r8
    4a64:	mov    %r8,0x7f70(%rbp)
    4a6b:	lea    0x7f80(%rbp),%r13
    4a72:	mov    %r13,0x8050(%rbp)
    4a79:	mov    %rcx,0x7f80(%rbp)
    4a80:	mov    0x7f78(%rbp),%r8
    4a87:	mov    0x7f70(%rbp),%r13
    4a8e:	cmp    %r13,%r8
    4a91:	jb     4751 <split_bench::main+0x751>
    4a97:	sub    %r13,%r8
    4a9a:	cmp    $0x8,%r8
    4a9e:	jbe    4751 <split_bench::main+0x751>
    4aa4:	mov    0x7f68(%rbp),%rdx
    4aab:	mov    %rdx,%r8
    4aae:	sub    %r13,%r8
    4ab1:	cmp    $0x8,%r8
    4ab5:	jb     478c <split_bench::main+0x78c>
    4abb:	mov    0x7f70(%rbp),%r8
    4ac2:	mov    0x7f60(%rbp),%r10
    4ac9:	mov    0x7f80(%rbp),%r9
    4ad0:	mov    %r9,(%r8,%r10,1)
    4ad4:	add    $0x8,%r8
    4ad8:	mov    %r8,0x7f70(%rbp)
    4adf:	mov    %rsi,0x7f80(%rbp)
    4ae6:	mov    0x7f78(%rbp),%r8
    4aed:	mov    0x7f70(%rbp),%r13
    4af4:	cmp    %r13,%r8
    4af7:	jb     4801 <split_bench::main+0x801>
    4afd:	sub    %r13,%r8
    4b00:	cmp    $0x8,%r8
    4b04:	jbe    4801 <split_bench::main+0x801>
    4b0a:	mov    0x7f68(%rbp),%rdx
    4b11:	mov    %rdx,%r8
    4b14:	sub    %r13,%r8
    4b17:	cmp    $0x8,%r8
    4b1b:	jb     482e <split_bench::main+0x82e>
    4b21:	mov    0x7f70(%rbp),%r8
    4b28:	mov    0x7f60(%rbp),%r10
    4b2f:	mov    0x7f80(%rbp),%r9
    4b36:	mov    %r9,(%r8,%r10,1)
    4b3a:	add    $0x8,%r8
    4b3e:	mov    %r8,0x7f70(%rbp)
    4b45:	test   %rax,%rax
    4b48:	je     4914 <split_bench::main+0x914>
    4b4e:	xor    %r13d,%r13d
    4b51:	jmp    4898 <split_bench::main+0x898>
    4b56:	lea    0x7f60(%rbp),%rdi
    4b5d:	mov    0x8050(%rbp),%rsi
    4b64:	mov    $0x8,%edx
    4b69:	call   6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    4b6e:	cmp    $0xff,%al
    4b71:	mov    0x8048(%rbp),%rax
    4b78:	je     4902 <split_bench::main+0x902>
    4b7e:	jmp    5483 <split_bench::main+0x1483>
    4b83:	add    $0x8,%r12
    4b87:	lea    (%rdx,%rdx,1),%r8
    4b8b:	cmp    %rdx,%r8
    4b8e:	mov    $0xffffffffffffffff,%rax
    4b95:	cmovb  %rax,%r8
    4b99:	cmp    %r8,%r12
    4b9c:	cmovb  %r8,%r12
    4ba0:	mov    $0x8,%r8d
    4ba6:	cmp    $0x8,%r12
    4baa:	cmovb  %r8,%r12
    4bae:	mov    0x7f60(%rbp),%rsi
    4bb5:	mov    0x8058(%rbp),%rdi
    4bbc:	mov    %r12,%rcx
    4bbf:	mov    $0x1,%r8d
    4bc5:	mov    $0x1,%r9d
    4bcb:	call   66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    4bd0:	mov    %rax,0x7f60(%rbp)
    4bd7:	mov    %r12,0x7f68(%rbp)
    4bde:	mov    0x8048(%rbp),%rax
    4be5:	jmp    48de <split_bench::main+0x8de>
    4bea:	mov    0x8050(%rbp),%r13
    4bf1:	mov    %rbx,0x7f80(%rbp)
    4bf8:	mov    0x7f78(%rbp),%r8
    4bff:	mov    0x7f70(%rbp),%r9
    4c06:	cmp    %r9,%r8
    4c09:	jb     4d86 <split_bench::main+0xd86>
    4c0f:	sub    %r9,%r8
    4c12:	cmp    $0x8,%r8
    4c16:	jbe    4d86 <split_bench::main+0xd86>
    4c1c:	lea    0x7f60(%rbp),%rdi
    4c23:	mov    %r13,%rsi
    4c26:	mov    $0x8,%edx
    4c2b:	call   6f10 <std::io::buf_writer::impl-BufWriter-W::gather#94315acf7edc8173>
    4c30:	lea    0x7f60(%rbp),%rdi
    4c37:	call   7110 <std::io::buf_writer::impl-BufWriter-W::write_pending#42f74f70c6b9e36a>
    4c3c:	cmp    $0xff,%al
    4c3f:	jne    5483 <split_bench::main+0x1483>
    4c45:	lea    0x7f60(%rbp),%rdi
    4c4c:	call   a290 <std::io::streams::impl-Write-for-Stdout::flush>
    4c51:	cmp    $0xff,%al
    4c54:	jne    5483 <split_bench::main+0x1483>
    4c5a:	mov    0x7f60(%rbp),%r12
    4c61:	mov    0x7f68(%rbp),%rbx
    4c68:	mov    0x7f70(%rbp),%r8
    4c6f:	mov    %r12,0x7fa0(%rbp)
    4c76:	mov    %r8,0x7fa8(%rbp)
    4c7d:	lea    0x1d3fc(%rip),%rdx        # 22080 <rattle_remainder+0xae0>
    4c84:	lea    0x7fa0(%rbp),%rsi
    4c8b:	mov    %r13,%rdi
    4c8e:	call   6e40 <std::io::output::write_from#b3840133d674acc5>
    4c93:	mov    %rdx,%r13
    4c96:	cmp    $0xff,%al
    4c99:	je     4cdf <split_bench::main+0xcdf>
    4c9b:	cmp    $0x3,%al
    4c9e:	jb     4cdf <split_bench::main+0xcdf>
    4ca0:	movq   $0x0,0x18(%rdx)
    4ca8:	mov    0x10(%rdx),%rdx
    4cac:	test   %rdx,%rdx
    4caf:	je     4cc6 <split_bench::main+0xcc6>
    4cb1:	mov    0x8(%r13),%rsi
    4cb5:	mov    0x8068(%rbp),%rdi
    4cbc:	mov    $0x1,%ecx
    4cc1:	call   117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4cc6:	mov    0x8068(%rbp),%rdi
    4ccd:	mov    %r13,%rsi
    4cd0:	mov    $0x28,%edx
    4cd5:	mov    $0x8,%ecx
    4cda:	call   117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4cdf:	mov    0x8068(%rbp),%r13
    4ce6:	test   %rbx,%rbx
    4ce9:	je     4cfe <split_bench::main+0xcfe>
    4ceb:	mov    %r13,%rdi
    4cee:	mov    %r12,%rsi
    4cf1:	mov    %rbx,%rdx
    4cf4:	mov    $0x1,%ecx
    4cf9:	call   117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4cfe:	mov    0x8088(%rbp),%rax
    4d05:	test   %rax,%rax
    4d08:	je     4d28 <split_bench::main+0xd28>
    4d0a:	lea    (%rax,%rax,8),%rdx
    4d0e:	shl    $0x3,%rdx
    4d12:	je     4d28 <split_bench::main+0xd28>
    4d14:	mov    %r13,%rdi
    4d17:	mov    0x8070(%rbp),%rsi
    4d1e:	mov    $0x8,%ecx
    4d23:	call   117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4d28:	movq   $0x0,0x7f10(%rbp)
    4d33:	mov    0x7f08(%rbp),%rdx
    4d3a:	test   %rdx,%rdx
    4d3d:	je     4d53 <split_bench::main+0xd53>
    4d3f:	mov    0x7f00(%rbp),%rsi
    4d46:	mov    %r13,%rdi
    4d49:	mov    $0x1,%ecx
    4d4e:	call   117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    4d53:	mov    0x8090(%rbp),%rdi
    4d5a:	call   8420 <std::io::shared_stream::impl-Stream-2::stop_buffering>
    4d5f:	xor    %eax,%eax
    4d61:	mov    0x80a8(%rbp),%r13
    4d68:	mov    0x80b0(%rbp),%r12
    4d6f:	mov    0x80b8(%rbp),%rbp
    4d76:	mov    0x81c0(%rsp),%rbx
    4d7e:	add    $0x81c8,%rsp
    4d85:	ret
    4d86:	lea    0x7f60(%rbp),%rdi
    4d8d:	mov    %r13,%rsi
    4d90:	mov    $0x8,%edx
    4d95:	call   6a30 <std::io::buf_writer::impl-BufWriter-W::write_all_past_room#2772649b33051446>
    4d9a:	cmp    $0xff,%al
    4d9d:	je     4c30 <split_bench::main+0xc30>
    4da3:	jmp    5483 <split_bench::main+0x1483>
    4da8:	shr    $0x8,%rax
    4dac:	movzbl %al,%r8d
    4db0:	cmp    $0x8,%r8
    4db4:	mov    $0x1d1a,%r9d
    4dba:	movabs $0x1918170a09080701,%rax
    4dc4:	cmovb  %rax,%r9
    4dc8:	shl    $0x3,%r8
    4dcc:	shrx   %r8,%r9,%r8
    4dd1:	movzbl %r8b,%r11d
    4dd5:	xor    %eax,%eax
    4dd7:	xor    %r9d,%r9d
    4dda:	xor    %r10d,%r10d
    4ddd:	xor    %r13d,%r13d
    4de0:	jmp    4f76 <split_bench::main+0xf76>
    4de5:	mov    %rsi,%r11
    4de8:	imul   %r8,%r11
    4dec:	mov    %rdx,%r9
    4def:	sub    %r11,%r9
    4df2:	cmp    %r9,%rdi
    4df5:	cmovb  %rdi,%r9
    4df9:	mov    %r9,(%rsp,%r10,8)
    4dfd:	lea    -0x1(%r8),%r11
    4e01:	imul   %rsi,%r11
    4e05:	sub    %r9,%rdx
    4e08:	mov    %rdx,%r9
    4e0b:	sub    %r11,%r9
    4e0e:	cmp    %r9,%rdi
    4e11:	cmovb  %rdi,%r9
    4e15:	mov    %r9,0x8(%rsp,%r10,8)
    4e1a:	lea    -0x2(%r8),%r11
    4e1e:	imul   %rsi,%r11
    4e22:	sub    %r9,%rdx
    4e25:	mov    %rdx,%r9
    4e28:	sub    %r11,%r9
    4e2b:	cmp    %r9,%rdi
    4e2e:	cmovb  %rdi,%r9
    4e32:	mov    %r9,0x10(%rsp,%r10,8)
    4e37:	lea    -0x3(%r8),%r11
    4e3b:	imul   %rsi,%r11
    4e3f:	sub    %r9,%rdx
    4e42:	mov    %rdx,%r9
    4e45:	sub    %r11,%r9
    4e48:	cmp    %r9,%rdi
    4e4b:	cmovb  %rdi,%r9
    4e4f:	mov    %r9,0x18(%rsp,%r10,8)
    4e54:	sub    %r9,%rdx
    4e57:	add    $0x4,%r10
    4e5b:	add    $0xfffffffffffffffc,%r8
    4e5f:	cmp    $0x4,%r8
    4e63:	ja     4de5 <split_bench::main+0xde5>
    4e65:	mov    %rsi,%r11
    4e68:	imul   %r8,%r11
    4e6c:	mov    %rdx,%r9
    4e6f:	sub    %r11,%r9
    4e72:	cmp    %r9,%rdi
    4e75:	cmovb  %rdi,%r9
    4e79:	mov    %r9,(%rsp,%r10,8)
    4e7d:	sub    %r9,%rdx
    4e80:	inc    %r10
    4e83:	dec    %r8
    4e86:	jne    4e65 <split_bench::main+0xe65>
    4e88:	jmp    4f58 <split_bench::main+0xf58>
    4e8d:	xor    %r8d,%r8d
    4e90:	cmp    $0x1c,%rax
    4e94:	jb     4ee3 <split_bench::main+0xee3>
    4e96:	lea    -0x4(%rax),%r10
    4e9a:	cmp    %r10,%r8
    4e9d:	jae    4ee3 <split_bench::main+0xee3>
    4e9f:	add    (%rsp,%r8,8),%rbx
    4ea3:	imul   %r12,%rbx
    4ea7:	rorx   $0x25,%rbx,%r9
    4ead:	add    0x8(%rsp,%r8,8),%r9
    4eb2:	imul   %r12,%r9
    4eb6:	rorx   $0x25,%r9,%r9
    4ebc:	add    0x10(%rsp,%r8,8),%r9
    4ec1:	imul   %r12,%r9
    4ec5:	rorx   $0x25,%r9,%r9
    4ecb:	add    0x18(%rsp,%r8,8),%r9
    4ed0:	imul   %r12,%r9
    4ed4:	rorx   $0x25,%r9,%rbx
    4eda:	add    $0x4,%r8
    4ede:	cmp    %r10,%r8
    4ee1:	jb     4e9f <split_bench::main+0xe9f>
    4ee3:	add    (%rsp,%r8,8),%rbx
    4ee7:	imul   %r12,%rbx
    4eeb:	rorx   $0x25,%rbx,%rbx
    4ef1:	inc    %r8
    4ef4:	cmp    %rax,%r8
    4ef7:	jb     4ee3 <split_bench::main+0xee3>
    4ef9:	mov    %rbx,0x7f58(%rbp)
    4f00:	inc    %rcx
    4f03:	cmp    0x8080(%rbp),%rcx
    4f0a:	jae    4fef <split_bench::main+0xfef>
    4f10:	mov    %rcx,0x8040(%rbp)
    4f17:	mov    0x8040(%rbp),%rax
    4f1e:	lea    (%rax,%rax,8),%r13
    4f22:	mov    0x8070(%rbp),%rcx
    4f29:	lea    (%rcx,%r13,8),%rdi
    4f2d:	call   ae60 <split_kernel::impl-SplitPlan::new>
    4f32:	cmp    $0x1,%al
    4f35:	je     4da8 <split_bench::main+0xda8>
    4f3b:	lea    0x1(%r8),%rax
    4f3f:	cmp    $0x1000,%rax
    4f46:	ja     5475 <split_bench::main+0x1475>
    4f4c:	xor    %r10d,%r10d
    4f4f:	test   %r8,%r8
    4f52:	jne    4e5f <split_bench::main+0xe5f>
    4f58:	mov    %rdx,(%rsp,%r10,8)
    4f5c:	mov    0x8070(%rbp),%rcx
    4f63:	mov    (%rcx,%r13,8),%r9
    4f67:	mov    %rax,%r11
    4f6a:	mov    $0x1,%r10d
    4f70:	mov    $0x2,%r13d
    4f76:	mov    0x8040(%rbp),%rcx
    4f7d:	add    %rcx,%rbx
    4f80:	imul   %r12,%rbx
    4f84:	rorx   $0x25,%rbx,%r8
    4f8a:	or     $0xd00,%r13
    4f91:	add    %r13,%r8
    4f94:	imul   %r12,%r8
    4f98:	rorx   $0x25,%r8,%r8
    4f9e:	add    %r8,%r10
    4fa1:	imul   %r12,%r10
    4fa5:	rorx   $0x25,%r10,%r8
    4fab:	add    %r8,%r11
    4fae:	imul   %r12,%r11
    4fb2:	rorx   $0x25,%r11,%r8
    4fb8:	add    %r8,%r9
    4fbb:	imul   %r12,%r9
    4fbf:	rorx   $0x25,%r9,%r8
    4fc5:	imul   %r12,%r8
    4fc9:	rorx   $0x25,%r8,%rbx
    4fcf:	test   %rax,%rax
    4fd2:	jne    4e8d <split_bench::main+0xe8d>
    4fd8:	mov    %rbx,0x7f58(%rbp)
    4fdf:	inc    %rcx
    4fe2:	cmp    0x8080(%rbp),%rcx
    4fe9:	jb     4f10 <split_bench::main+0xf10>
    4fef:	vxorps %xmm0,%xmm0,%xmm0
    4ff3:	vmovups %xmm0,0x7f80(%rbp)
    4ffb:	lea    0x7f80(%rbp),%rsi
    5002:	mov    $0x1,%edi
    5007:	call   18f40 <_clock_gettime>
    500c:	test   %rax,%rax
    500f:	jne    5475 <split_bench::main+0x1475>
    5015:	mov    0x7f80(%rbp),%rdi
    501c:	mov    0x7f88(%rbp),%rsi
    5023:	call   aaf0 <std::time::clock::impl-Reading::decode>
    5028:	movabs $0x8000000000000000,%rcx
    5032:	add    %rcx,%rax
    5035:	mov    %edx,%r9d
    5038:	mov    %r9,%rdx
    503b:	movabs $0x44b82fa0a,%rbx
    5045:	mulx   %rbx,%r13,%r13
    504a:	lea    (%rax,%r13,1),%r11
    504e:	cmp    %rax,%r11
    5051:	mov    %r11,%r10
    5054:	mov    $0xffffffffffffffff,%rsi
    505b:	cmovb  %rsi,%r10
    505f:	mov    0x8050(%rbp),%r8
    5066:	add    %rcx,%r8
    5069:	mov    %r8,0x8050(%rbp)
    5070:	mov    0x8060(%rbp),%edx
    5076:	mulx   %rbx,%rcx,%rcx
    507b:	lea    (%r8,%rcx,1),%rbx
    507f:	cmp    %r8,%rbx
    5082:	mov    %rbx,%r8
    5085:	cmovb  %rsi,%r8
    5089:	cmp    %r8,%r10
    508c:	jb     50ef <split_bench::main+0x10ef>
    508e:	sub    %r8,%r10
    5091:	imul   $0x3b9aca00,%r13,%r8
    5098:	sub    %r8,%r9
    509b:	lea    -0x3b9aca00(%r9),%r8
    50a2:	cmp    $0x3b9aca00,%r9
    50a9:	cmovb  %r9,%r8
    50ad:	cmp    %rax,%r11
    50b0:	mov    $0x3b9ac9ff,%r11d
    50b6:	cmovb  %r11,%r8
    50ba:	imul   $0x3b9aca00,%rcx,%r9
    50c1:	sub    %r9,%rdx
    50c4:	lea    -0x3b9aca00(%rdx),%r9
    50cb:	cmp    $0x3b9aca00,%rdx
    50d2:	cmovb  %rdx,%r9
    50d6:	cmp    0x8050(%rbp),%rbx
    50dd:	cmovb  %r11,%r9
    50e1:	cmp    %r9d,%r8d
    50e4:	jae    50f7 <split_bench::main+0x10f7>
    50e6:	test   %r10,%r10
    50e9:	jne    521f <split_bench::main+0x121f>
    50ef:	xor    %r8d,%r8d
    50f2:	xor    %r10d,%r10d
    50f5:	jmp    50fa <split_bench::main+0x10fa>
    50f7:	sub    %r9d,%r8d
    50fa:	imul   $0x3b9aca00,%r10,%r11
    5101:	mov    %r10,%rdx
    5104:	mov    $0x3b9aca00,%eax
    5109:	mulx   %rax,%r9,%r9
    510e:	add    %r11,%r8
    5111:	adc    $0x0,%r9
    5115:	mov    %r8,0x7f70(%rbp)
    511c:	mov    %r9,0x7f78(%rbp)
    5123:	movw   $0xffff,0x8012(%rbp)
    512c:	lea    -0x3023(%rip),%rsi        # 2110 <_table_built_in-0xca0>
    5133:	lea    0x7f80(%rbp),%rdi
    513a:	xor    %edx,%edx
    513c:	call   9db0 <std::fmt::printing::output::impl-Arguments::begin>
    5141:	lea    -0x3038(%rip),%rbx        # 2110 <_table_built_in-0xca0>
    5148:	lea    0x7f50(%rbp),%rsi
    514f:	mov    %rax,%rdi
    5152:	mov    %rbx,%rdx
    5155:	mov    $0x1,%ecx
    515a:	call   7290 <std::fmt::printing::impl-Printer-2::display#f0ae9f4ee9232a26>
    515f:	lea    0x7f58(%rbp),%rsi
    5166:	mov    %rax,%rdi
    5169:	mov    %rbx,%rdx
    516c:	mov    $0x1,%ecx
    5171:	call   7e70 <std::fmt::printing::impl-Printer-2::display#42fa22200d39c8f6>
    5176:	lea    -0x305d(%rip),%rdx        # 2120 <_table_built_in-0xc90>
    517d:	lea    0x7f70(%rbp),%rsi
    5184:	mov    %rax,%rdi
    5187:	mov    $0x1,%ecx
    518c:	call   7f50 <std::fmt::printing::impl-Printer-2::display#abf6e0eb27c0d9b6>
    5191:	mov    %rax,%rdi
    5194:	call   8630 <std::fmt::printing::impl-Printer::print>
    5199:	mov    0x7f50(%rbp),%r8
    51a0:	inc    %r8
    51a3:	mov    %r8,0x7f50(%rbp)
    51aa:	cmp    0x8058(%rbp),%r8
    51b1:	ja     5231 <split_bench::main+0x1231>
    51b3:	movq   $0x0,0x7f58(%rbp)
    51be:	vxorps %xmm0,%xmm0,%xmm0
    51c2:	vmovups %xmm0,0x7f70(%rbp)
    51ca:	lea    0x7f70(%rbp),%rsi
    51d1:	mov    $0x1,%edi
    51d6:	vzeroupper
    51d9:	call   18f40 <_clock_gettime>
    51de:	test   %rax,%rax
    51e1:	jne    5475 <split_bench::main+0x1475>
    51e7:	mov    0x7f70(%rbp),%rdi
    51ee:	mov    0x7f78(%rbp),%rsi
    51f5:	call   aaf0 <std::time::clock::impl-Reading::decode>
    51fa:	mov    %rax,0x8050(%rbp)
    5201:	mov    %rdx,0x8060(%rbp)
    5208:	movq   $0x0,0x8040(%rbp)
    5213:	mov    0x7f58(%rbp),%rbx
    521a:	jmp    4f17 <split_bench::main+0xf17>
    521f:	dec    %r10
    5222:	add    $0x3b9aca00,%r8
    5229:	sub    %r9d,%r8d
    522c:	jmp    50fa <split_bench::main+0x10fa>
    5231:	mov    0x8088(%rbp),%rax
    5238:	test   %rax,%rax
    523b:	je     525f <split_bench::main+0x125f>
    523d:	lea    (%rax,%rax,8),%rdx
    5241:	shl    $0x3,%rdx
    5245:	je     525f <split_bench::main+0x125f>
    5247:	mov    0x8068(%rbp),%rdi
    524e:	mov    0x8070(%rbp),%rsi
    5255:	mov    $0x8,%ecx
    525a:	call   117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    525f:	movq   $0x0,0x7f10(%rbp)
    526a:	mov    0x7f08(%rbp),%rdx
    5271:	test   %rdx,%rdx
    5274:	je     4d53 <split_bench::main+0xd53>
    527a:	mov    0x7f00(%rbp),%rsi
    5281:	mov    0x8068(%rbp),%rdi
    5288:	jmp    4d49 <split_bench::main+0xd49>
    528d:	mov    %r8,0x8060(%rbp)
    5294:	mov    %rdi,0x8050(%rbp)
    529b:	mov    %rdx,0x8078(%rbp)
    52a2:	mov    %rcx,0x8048(%rbp)
    52a9:	mov    %rax,0x8098(%rbp)
    52b0:	lea    (%r10,%r10,1),%r9
    52b4:	cmp    $0x4,%r9
    52b8:	mov    $0x4,%eax
    52bd:	cmovb  %rax,%r9
    52c1:	lea    0x7f60(%rbp),%rdi
    52c8:	mov    %r11,%rsi
    52cb:	mov    %r10,%rdx
    52ce:	mov    %r9,%rcx
    52d1:	mov    $0x48,%r8d
    52d7:	mov    %r9,0x8088(%rbp)
    52de:	mov    $0x8,%r9d
    52e4:	call   66e0 <alloc::vec::buffer::resize_or_abort#860bcf57ce3e7fa5>
    52e9:	mov    %rax,%r11
    52ec:	mov    0x8080(%rbp),%r10
    52f3:	mov    0x8060(%rbp),%r8
    52fa:	mov    0x8050(%rbp),%rdi
    5301:	mov    0x8040(%rbp),%rsi
    5308:	mov    0x8078(%rbp),%rdx
    530f:	mov    0x8048(%rbp),%rcx
    5316:	mov    0x8098(%rbp),%rax
    531d:	jmp    4296 <split_bench::main+0x296>
    5322:	cmp    $0x40,%r10
    5326:	jbe    539c <split_bench::main+0x139c>
    5328:	cmp    $0x80,%r10
    532f:	jbe    53b0 <split_bench::main+0x13b0>
    5331:	vmovups %xmm1,(%r9)
    5336:	vmovups %xmm1,0x10(%r9)
    533c:	add    $0xffffffffffffff80,%r10
    5340:	mov    %r9,%r11
    5343:	and    $0x1f,%r11d
    5347:	mov    $0x20,%r8d
    534d:	sub    %r11,%r8
    5350:	cmp    %r10,%r8
    5353:	jae    537c <split_bench::main+0x137c>
    5355:	vmovups %ymm0,(%r9,%r8,1)
    535b:	vmovups %ymm0,0x20(%r9,%r8,1)
    5362:	vmovups %ymm0,0x40(%r9,%r8,1)
    5369:	vmovups %ymm0,0x60(%r9,%r8,1)
    5370:	add    $0x80,%r8
    5377:	cmp    %r10,%r8
    537a:	jb     5355 <split_bench::main+0x1355>
    537c:	vmovups %ymm0,(%r9,%r10,1)
    5382:	vmovups %ymm0,0x20(%r9,%r10,1)
    5389:	vmovups %ymm0,0x40(%r9,%r10,1)
    5390:	vmovups %ymm0,0x60(%r9,%r10,1)
    5397:	jmp    43b2 <split_bench::main+0x3b2>
    539c:	vmovups %ymm0,(%r9)
    53a1:	add    $0xffffffffffffffe0,%r10
    53a5:	vmovups %ymm0,(%r9,%r10,1)
    53ab:	jmp    43b2 <split_bench::main+0x3b2>
    53b0:	vmovups %ymm0,(%r9)
    53b5:	vmovups %ymm0,0x20(%r9)
    53bb:	add    $0xffffffffffffffc0,%r10
    53bf:	vmovups %ymm0,(%r9,%r10,1)
    53c5:	vmovups %ymm0,0x20(%r9,%r10,1)
    53cc:	jmp    43b2 <split_bench::main+0x3b2>
    53d1:	lea    -0x3398(%rip),%rdi        # 2040 <_table_built_in-0xd70>
    53d8:	mov    $0xc,%esi
    53dd:	jmp    53eb <split_bench::main+0x13eb>
    53df:	lea    -0x3386(%rip),%rdi        # 2060 <_table_built_in-0xd50>
    53e6:	mov    $0x9,%esi
    53eb:	call   54a0 <split_bench::reject>
    53f0:	ud2
    53f2:	lea    -0x3389(%rip),%rdi        # 2070 <_table_built_in-0xd40>
    53f9:	mov    $0x17,%esi
    53fe:	jmp    53eb <split_bench::main+0x13eb>
    5400:	lea    -0x3377(%rip),%rdi        # 2090 <_table_built_in-0xd20>
    5407:	mov    $0xf,%esi
    540c:	jmp    53eb <split_bench::main+0x13eb>
    540e:	lea    -0x3375(%rip),%rdi        # 20a0 <_table_built_in-0xd10>
    5415:	mov    $0xa,%esi
    541a:	jmp    53eb <split_bench::main+0x13eb>
    541c:	lea    -0x3373(%rip),%rdi        # 20b0 <_table_built_in-0xd00>
    5423:	jmp    53d8 <split_bench::main+0x13d8>
    5425:	lea    -0x336c(%rip),%rdi        # 20c0 <_table_built_in-0xcf0>
    542c:	jmp    5407 <split_bench::main+0x1407>
    542e:	lea    -0x3365(%rip),%rdi        # 20d0 <_table_built_in-0xce0>
    5435:	jmp    53d8 <split_bench::main+0x13d8>
    5437:	lea    -0x335e(%rip),%rdi        # 20e0 <_table_built_in-0xcd0>
    543e:	jmp    5407 <split_bench::main+0x1407>
    5440:	lea    -0x3357(%rip),%rdi        # 20f0 <_table_built_in-0xcc0>
    5447:	mov    $0x13,%esi
    544c:	jmp    53eb <split_bench::main+0x13eb>
    544e:	lea    -0x3425(%rip),%rdi        # 2030 <_table_built_in-0xd80>
    5455:	mov    $0xe,%esi
    545a:	jmp    53eb <split_bench::main+0x13eb>
    545c:	test   %rdx,%rdx
    545f:	je     5475 <split_bench::main+0x1475>
    5461:	mov    0x8068(%rbp),%rdi
    5468:	mov    %rax,%rsi
    546b:	mov    $0x1,%ecx
    5470:	call   117e0 <heap::alloc::impl-Allocator-for-Heap::deallocate>
    5475:	call   18e70 <_panic>
    547a:	ud2
    547c:	call   ab20 <alloc::alloc::out_of_memory>
    5481:	ud2
    5483:	lea    -0x2f3a(%rip),%rdi        # 2550 <_table_built_in-0x860>
    548a:	mov    $0x2b,%esi
    548f:	xor    %edx,%edx
    5491:	xor    %ecx,%ecx
    5493:	call   14be0 <core::panicking::abort>
    5498:	ud2
    549a:	int3
    549b:	int3
    549c:	int3
    549d:	int3
    549e:	int3
    549f:	int3
