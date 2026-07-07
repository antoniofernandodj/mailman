use glacier_ui::{EngineMessage, GlacierUI};
use iced::{widget::text, window, Color, Element, Subscription, Task};
use std::time::Duration;

struct App {
    motor: GlacierUI,
}

impl App {
    fn new() -> (Self, Task<EngineMessage>) {
        let mut motor = GlacierUI::new();
        if let Err(e) = motor.register_component("mailman", "templates/mailman.xml") {
            eprintln!("Erro ao registrar: {}", e);
        }
        motor.set_initial_screen("mailman");
        (Self { motor }, Task::none())
    }

    fn update(&mut self, message: EngineMessage) -> Task<EngineMessage> {
        self.motor.dispatch(&message)
    }

    fn view(&self) -> Element<'_, EngineMessage> {
        self.motor.render_current().unwrap_or_else(|e| {
            text(format!("Erro ao renderizar: {}", e))
                .color(Color::from_rgb(1.0, 0.0, 0.0))
                .into()
        })
    }

    fn subscription(&self) -> Subscription<EngineMessage> {
        GlacierUI::reload_subscription(Duration::from_millis(500))
    }
}

fn main() -> iced::Result {
    let icon = window::icon::from_file_data(
        include_bytes!("../assets/icon.png"),
        None,
    )
    .ok();

    iced::application(App::new, App::update, App::view)
        .subscription(App::subscription)
        .title("Mailman")
        .window(window::Settings {
            icon,
            ..Default::default()
        })
        .run()
}
