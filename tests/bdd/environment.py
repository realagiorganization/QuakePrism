import signal
import time


def after_scenario(context, scenario):
    proc = getattr(context, "quakeprism_proc", None)
    if proc is None:
        return
    if proc.poll() is None:
        proc.send_signal(signal.SIGTERM)
        try:
            proc.wait(timeout=5)
        except Exception:
            proc.kill()
    time.sleep(0.5)
