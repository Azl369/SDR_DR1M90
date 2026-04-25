import random
import time
import tkinter as tk
from dataclasses import dataclass


# =========================
# 纯 tkinter 版 练定位 / Aim Trainer
# 无需安装第三方库，直接运行：python aim_trainer_python.py
# =========================

WIDTH = 1100
HEIGHT = 720
TOP_BAR_H = 90
GAME_TIME = 60  # 秒
BG = "#12141a"
PANEL = "#1c1f28"
GRID = "#191c24"
TEXT = "#ebeef5"
SUBTEXT = "#a0a8b8"
TARGET_COLORS = ["#ff6384", "#ff9f40", "#ffcd56", "#4bc0c0", "#36a2eb", "#9966ff"]


@dataclass
class Target:
    x: int
    y: int
    r: int
    color: str
    born_time: float


class AimTrainerApp:
    def __init__(self, root: tk.Tk):
        self.root = root
        self.root.title("练定位 / Aim Trainer - tkinter版")
        self.root.geometry(f"{WIDTH}x{HEIGHT}")
        self.root.minsize(900, 600)
        self.root.configure(bg=BG)

        self.canvas = tk.Canvas(root, width=WIDTH, height=HEIGHT, bg=BG, highlightthickness=0)
        self.canvas.pack(fill="both", expand=True)

        self.state = "menu"
        self.difficulty = "normal"
        self.target = None
        self.target_items = []
        self.floating_items = []

        self.score = 0
        self.shots = 0
        self.hits = 0
        self.combo = 0
        self.best_combo = 0
        self.reaction_times = []
        self.start_time = None
        self.end_time = None
        self.remaining = GAME_TIME

        self.crosshair_items = []
        self.mouse_x = WIDTH // 2
        self.mouse_y = HEIGHT // 2

        self.root.bind("<Button-1>", self.on_click)
        self.root.bind("<Motion>", self.on_mouse_move)
        self.root.bind("<Key>", self.on_key)
        self.root.bind("<Escape>", lambda e: self.root.destroy())
        self.root.bind("<Configure>", self.on_resize)

        self.draw_scene()
        self.loop_update()

    def on_resize(self, event):
        if event.widget == self.root:
            self.canvas.config(width=event.width, height=event.height)
            self.draw_scene()

    def get_size(self):
        w = max(900, self.canvas.winfo_width())
        h = max(600, self.canvas.winfo_height())
        return w, h

    def difficulty_radius(self):
        if self.difficulty == "easy":
            return random.randint(34, 44)
        if self.difficulty == "hard":
            return random.randint(18, 28)
        return random.randint(26, 36)

    def spawn_target(self):
        w, h = self.get_size()
        r = self.difficulty_radius()
        pad = 80
        x = random.randint(pad + r, w - pad - r)
        y = random.randint(TOP_BAR_H + 30 + r, h - pad - r)
        self.target = Target(x=x, y=y, r=r, color=random.choice(TARGET_COLORS), born_time=time.time())

    def start_game(self):
        self.state = "playing"
        self.score = 0
        self.shots = 0
        self.hits = 0
        self.combo = 0
        self.best_combo = 0
        self.reaction_times = []
        self.floating_items = []
        self.start_time = time.time()
        self.end_time = self.start_time + GAME_TIME
        self.spawn_target()
        self.draw_scene()

    def end_game(self):
        self.state = "result"
        self.target = None
        self.draw_scene()

    def accuracy(self):
        return (self.hits / self.shots * 100) if self.shots else 0.0

    def avg_reaction(self):
        return (sum(self.reaction_times) / len(self.reaction_times) * 1000) if self.reaction_times else 0.0

    def cpm(self):
        if not self.start_time:
            return 0.0
        elapsed = max(0.001, min(GAME_TIME, time.time() - self.start_time))
        return self.hits / elapsed * 60

    def add_floating_text(self, x, y, text, color):
        self.floating_items.append({"x": x, "y": y, "text": text, "color": color, "life": 40})

    def on_click(self, event):
        self.mouse_x, self.mouse_y = event.x, event.y
        if self.state != "playing":
            return

        self.shots += 1
        if self.target:
            dx = event.x - self.target.x
            dy = event.y - self.target.y
            if dx * dx + dy * dy <= self.target.r * self.target.r:
                self.hits += 1
                self.combo += 1
                self.best_combo = max(self.best_combo, self.combo)
                rt = time.time() - self.target.born_time
                self.reaction_times.append(rt)
                bonus = min(100, max(0, int((1.0 - rt) * 100)))
                gain = 100 + bonus + self.combo * 2
                self.score += gain
                self.add_floating_text(event.x + 8, event.y - 8, f"+{gain}", "#78ffa0")
                self.spawn_target()
                self.draw_scene()
                return

        self.combo = 0
        self.score = max(0, self.score - 20)
        self.add_floating_text(event.x + 8, event.y - 8, "Miss", "#ff7878")
        self.draw_scene()

    def on_mouse_move(self, event):
        self.mouse_x, self.mouse_y = event.x, event.y
        if self.state == "playing":
            self.draw_crosshair_only()

    def on_key(self, event):
        key = event.keysym.lower()

        if self.state == "menu":
            if key == "1":
                self.difficulty = "easy"
                self.draw_scene()
            elif key == "2":
                self.difficulty = "normal"
                self.draw_scene()
            elif key == "3":
                self.difficulty = "hard"
                self.draw_scene()
            elif key in ("return", "kp_enter"):
                self.start_game()

        elif self.state == "result":
            if key == "r":
                self.start_game()

    def draw_background(self):
        self.canvas.delete("all")
        w, h = self.get_size()
        self.canvas.create_rectangle(0, 0, w, h, fill=BG, outline="")
        for x in range(0, w, 40):
            self.canvas.create_line(x, 0, x, h, fill=GRID)
        for y in range(0, h, 40):
            self.canvas.create_line(0, y, w, y, fill=GRID)

    def draw_top_panel(self):
        w, _ = self.get_size()
        self.canvas.create_rectangle(0, 0, w, TOP_BAR_H, fill=PANEL, outline="")
        items = [
            f"分数: {self.score}",
            f"命中: {self.hits}",
            f"射击: {self.shots}",
            f"命中率: {self.accuracy():.1f}%",
            f"连击: {self.combo}",
            f"剩余: {self.remaining:.1f}s",
        ]
        x = 24
        for t in items:
            item = self.canvas.create_text(x, 32, text=t, fill=TEXT, font=("Microsoft YaHei", 18, "bold"), anchor="nw")
            bbox = self.canvas.bbox(item)
            x = bbox[2] + 28 if bbox else x + 150

    def draw_target(self):
        self.target_items.clear()
        if not self.target:
            return
        x, y, r = self.target.x, self.target.y, self.target.r
        c = self.target.color
        self.target_items.append(self.canvas.create_oval(x-r, y-r, x+r, y+r, fill=c, outline="#ffffff", width=2))
        r2 = int(r * 0.66)
        r3 = int(r * 0.33)
        self.target_items.append(self.canvas.create_oval(x-r2, y-r2, x+r2, y+r2, fill="#f5f5f5", outline=""))
        self.target_items.append(self.canvas.create_oval(x-r3, y-r3, x+r3, y+r3, fill=c, outline=""))

    def draw_floating_texts(self):
        for ft in self.floating_items:
            self.canvas.create_text(ft["x"], ft["y"], text=ft["text"], fill=ft["color"], font=("Arial", 14, "bold"), anchor="nw")

    def draw_crosshair_only(self):
        for item in self.crosshair_items:
            self.canvas.delete(item)
        self.crosshair_items.clear()
        if self.state != "playing":
            return
        mx, my = self.mouse_x, self.mouse_y
        self.crosshair_items.extend([
            self.canvas.create_oval(mx - 16, my - 16, mx + 16, my + 16, outline="#ffffff", width=1),
            self.canvas.create_line(mx - 24, my, mx - 6, my, fill="#ffffff", width=2),
            self.canvas.create_line(mx + 6, my, mx + 24, my, fill="#ffffff", width=2),
            self.canvas.create_line(mx, my - 24, mx, my - 6, fill="#ffffff", width=2),
            self.canvas.create_line(mx, my + 6, mx, my + 24, fill="#ffffff", width=2),
        ])

    def draw_menu(self):
        w, h = self.get_size()
        self.canvas.create_text(w/2, 180, text="练定位 / Aim Trainer", fill=TEXT, font=("Microsoft YaHei", 30, "bold"))
        self.canvas.create_text(w/2, 280, text="左键点击目标，60 秒内尽量多拿分", fill=TEXT, font=("Microsoft YaHei", 18, "bold"))
        self.canvas.create_text(w/2, 340, text="1=简单   2=普通   3=困难   Enter=开始", fill=SUBTEXT, font=("Microsoft YaHei", 14))
        self.canvas.create_text(w/2, 380, text=f"当前难度: {self.difficulty}", fill="#78c8ff", font=("Microsoft YaHei", 16, "bold"))

        sample_r = {"easy": 42, "normal": 32, "hard": 22}[self.difficulty]
        x, y = w // 2, 500
        self.canvas.create_oval(x-sample_r, y-sample_r, x+sample_r, y+sample_r, fill="#ff6384", outline="#ffffff", width=2)
        self.canvas.create_oval(x-int(sample_r*0.66), y-int(sample_r*0.66), x+int(sample_r*0.66), y+int(sample_r*0.66), fill="#f5f5f5", outline="")
        self.canvas.create_oval(x-int(sample_r*0.33), y-int(sample_r*0.33), x+int(sample_r*0.33), y+int(sample_r*0.33), fill="#ff6384", outline="")

    def draw_result(self):
        w, _ = self.get_size()
        lines = [
            "本局结束",
            f"分数: {self.score}",
            f"命中数: {self.hits}",
            f"命中率: {self.accuracy():.1f}%",
            f"平均反应: {self.avg_reaction():.0f} ms",
            f"每分钟命中: {self.cpm():.1f}",
            f"最高连击: {self.best_combo}",
            "R = 再来一局    ESC = 退出",
        ]
        y = 160
        for i, line in enumerate(lines):
            size = 30 if i == 0 else 18
            weight = "bold" if i == 0 else "normal"
            color = TEXT if i < 7 else SUBTEXT
            self.canvas.create_text(w/2, y, text=line, fill=color, font=("Microsoft YaHei", size, weight))
            y += 52 if i == 0 else 46

    def draw_scene(self):
        self.draw_background()
        if self.state == "menu":
            self.draw_menu()
        elif self.state == "playing":
            self.draw_top_panel()
            self.draw_target()
            self.draw_floating_texts()
            self.draw_crosshair_only()
        elif self.state == "result":
            self.draw_result()

    def loop_update(self):
        if self.state == "playing":
            self.remaining = max(0, self.end_time - time.time()) if self.end_time else GAME_TIME
            if self.remaining <= 0:
                self.end_game()
            else:
                for ft in self.floating_items:
                    ft["y"] -= 1
                    ft["life"] -= 1
                self.floating_items = [ft for ft in self.floating_items if ft["life"] > 0]
                self.draw_scene()

        self.root.after(16, self.loop_update)


def main():
    root = tk.Tk()
    app = AimTrainerApp(root)
    root.mainloop()


if __name__ == "__main__":
    main()
