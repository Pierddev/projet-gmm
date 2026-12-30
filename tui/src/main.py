import os
import httpx

from textual.app import App, ComposeResult
from textual.widgets import Header, Footer, Static, Button


API_URL = os.getenv("API_URL", "http://localhost:8000")


class MyTUI(App):

    CSS = """
    Screen {
        align: center middle;
    }

    #status {
        margin: 2;
        padding: 2;
        border: round green;
        width: 60;
        height: 7;
    }
    """

    def compose(self) -> ComposeResult:
        yield Header()
        yield Static("Application Dashboard", id="status")
        yield Button("Check API", id="check")
        yield Button("Check Database", id="database")
        yield Footer()

    async def on_button_pressed(self, event: Button.Pressed):
        status = self.query_one("#status", Static)

        try:
            async with httpx.AsyncClient() as client:

                if event.button.id == "check":
                    response = await client.get(API_URL + "/health")

                elif event.button.id == "database":
                    response = await client.get(API_URL + "/db")

                response.raise_for_status()
                status.update(str(response.json()))

        except Exception as e:
            status.update(f"Error: {e}")


if __name__ == "__main__":
    MyTUI().run()