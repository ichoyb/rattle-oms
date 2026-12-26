// Injected only into a disposable copy of the pinned upstream integration tests.
#[test]
fn oms_split_probe() {
    use std::io::Write;
    let data = std::fs::read_to_string(std::env::var_os("OMS_INPUT").unwrap()).unwrap();
    let mut report = std::fs::File::create(std::env::var_os("OMS_OUTPUT").unwrap()).unwrap();
    let optional = |s| if s == "-" { None } else { Some(s) };
    for line in data.lines() {
        let fields: Vec<_> = line.split('\t').collect();
        let [id, qty, step, min, max, cap, kind, tif] = fields[..] else {
            panic!("invalid row {line}");
        };
        let fixture = SplitFixture::new(step, optional(min), optional(max));
        let order_type = match kind {
            "Limit" => OrderType::Limit,
            "Market" => OrderType::Market,
            _ => panic!("unsupported order type"),
        };
        let time_in_force = match tif {
            "Gtc" => TimeInForce::Gtc,
            "Ioc" => TimeInForce::Ioc,
            "Fok" => TimeInForce::Fok,
            _ => panic!("unsupported time in force"),
        };
        let order = build_order(order_type, qty, optional(cap))
            .time_in_force(time_in_force)
            .build();
        fixture.submit(&order);
        let sent = fixture.submissions.borrow();
        if sent.is_empty() {
            let cached = fixture.order(order.client_order_id());
            assert_eq!(cached.status(), OrderStatus::Denied);
            let OrderEventAny::Denied(event) = cached.last_event() else {
                panic!("missing denial for {id}");
            };
            writeln!(report, "{id}\tDENIED\t{}", event.reason).unwrap();
        } else {
            write!(report, "{id}\tOK").unwrap();
            for child in sent.iter() {
                write!(report, " {}", child.order_init.quantity).unwrap();
            }
            writeln!(report).unwrap();
        }
    }
}
