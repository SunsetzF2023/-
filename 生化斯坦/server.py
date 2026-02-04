#!/usr/bin/env python3
import http.server
import socketserver
import os
import webbrowser
from threading import Timer

# 设置端口
PORT = 8000

# 切换到脚本所在目录
os.chdir(os.path.dirname(os.path.abspath(__file__)))

class MyHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        # 添加CORS头，允许跨域请求
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        # 设置正确的MIME类型
        if self.path.endswith('.js'):
            self.send_header('Content-Type', 'application/javascript')
        elif self.path.endswith('.css'):
            self.send_header('Content-Type', 'text/css')
        super().end_headers()

    def log_message(self, format, *args):
        # 自定义日志格式
        print(f"[{self.log_date_time_string()}] {format % args}")

def open_browser():
    """延迟打开浏览器"""
    webbrowser.open(f'http://localhost:{PORT}')

if __name__ == "__main__":
    try:
        with socketserver.TCPServer(("", PORT), MyHTTPRequestHandler) as httpd:
            print(f"🚀 修仙宗门模拟器服务器启动成功！")
            print(f"📍 服务地址: http://localhost:{PORT}")
            print(f"📁 服务目录: {os.getcwd()}")
            print(f"🎮 游戏地址: http://localhost:{PORT}/index.html")
            print("⏹️  按 Ctrl+C 停止服务器")
            print("-" * 50)
            
            # 延迟2秒后自动打开浏览器
            Timer(2.0, open_browser).start()
            
            httpd.serve_forever()
            
    except KeyboardInterrupt:
        print("\n⏹️  服务器已停止")
    except OSError as e:
        if e.errno == 48:  # Address already in use
            print(f"❌ 端口 {PORT} 已被占用，请尝试其他端口")
            print("💡 您可以修改脚本中的 PORT 变量来使用其他端口")
        else:
            print(f"❌ 启动服务器时出错: {e}")
    except Exception as e:
        print(f"❌ 未知错误: {e}")
