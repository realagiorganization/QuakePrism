import os
import signal
import subprocess
import time

from behave import given, then, when


WINDOW_TITLE = "QuakePrism"


def _wait_for_window(title, timeout=20):
    deadline = time.time() + timeout
    while time.time() < deadline:
        result = subprocess.run(
            ["xdotool", "search", "--onlyvisible", "--name", title],
            capture_output=True,
            text=True,
        )
        if result.returncode == 0:
            window_ids = [item for item in result.stdout.split() if item.strip()]
            if window_ids:
                return window_ids[0]
        time.sleep(0.5)
    raise AssertionError(f"Window '{title}' did not appear within {timeout}s")


@given("QuakePrism is running")
def step_quakeprism_running(context):
    binary_path = os.environ.get("QUAKEPRISM_BIN", "./build/QuakePrism")
    env = os.environ.copy()
    context.quakeprism_proc = subprocess.Popen([binary_path], env=env)
    context.quakeprism_window_id = _wait_for_window(WINDOW_TITLE)


@when("I click the main window")
def step_click_main_window(context):
    window_id = context.quakeprism_window_id
    subprocess.run(["xdotool", "windowactivate", "--sync", window_id], check=True)
    subprocess.run(["xdotool", "mousemove", "--window", window_id, "80", "80"], check=True)
    subprocess.run(["xdotool", "click", "1"], check=True)


@then("I capture a screenshot")
def step_capture_screenshot(context):
    artifacts_dir = os.environ.get("ARTIFACTS_DIR", "./artifacts")
    os.makedirs(artifacts_dir, exist_ok=True)
    screenshot_path = os.path.join(artifacts_dir, "quakeprism_screenshot.png")
    subprocess.run(["import", "-window", "root", screenshot_path], check=True)

    # Ensure the app process stays alive long enough for the capture.
    if context.quakeprism_proc.poll() is not None:
        raise AssertionError("QuakePrism exited before screenshot capture")
