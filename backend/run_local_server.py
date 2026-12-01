import sys
import os
import socket
from pathlib import Path

# Add backend to sys.path
backend_dir = str(Path(__file__).resolve().parent)
if backend_dir not in sys.path:
    sys.path.insert(0, backend_dir)

os.environ.setdefault("USE_TF", "0")
os.environ.setdefault("USE_TORCH", "1")
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "3")
os.environ.setdefault("KMP_DUPLICATE_LIB_OK", "TRUE")

def get_local_ip():
    """Finds the primary local LAN IP address of this machine."""
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "127.0.0.1"

def start_server():
    local_ip = get_local_ip()
    port = 8000
    
    print("\n" + "=" * 65)
    print("      AgriAI LOCAL SERVER & MOBILE CONNECTIVITY HUB")
    print("=" * 65)
    print(f"  [+] Host Machine:         Windows (Local)")
    print(f"  [+] Localhost URL:        http://localhost:{port}")
    print(f"  [+] Swagger API Docs:     http://localhost:{port}/docs")
    print(f"  [+] Mobile Wi-Fi (LAN):   http://{local_ip}:{port}/api")
    print("=" * 65)

    # Check for Ngrok
    tunnel_url = None
    try:
        from pyngrok import ngrok, conf
        # Check if auth token exists
        token = os.environ.get("NGROK_AUTHTOKEN")
        if token:
            ngrok.set_auth_token(token)
        
        try:
            tunnel = ngrok.connect(port, "http")
            tunnel_url = tunnel.public_url
            print(f"  [✓] NGROK PUBLIC TUNNEL:  {tunnel_url}")
            print(f"  [✓] Mobile 4G/Remote API: {tunnel_url}/api")
            print("=" * 65)
        except Exception as e:
            if "authentication failed" in str(e).lower() or "authtoken" in str(e).lower():
                print("  [i] Ngrok Note: Free authtoken needed for public internet tunnel.")
                print("      Sign up at https://dashboard.ngrok.com (free) and set token with:")
                print("      python -m pyngrok.ngrok config add-authtoken <YOUR_TOKEN>")
                print("=" * 65)
    except ImportError:
        pass

    print("\n  >> INSTRUCTIONS FOR MOBILE APP:")
    if tunnel_url:
        print(f"  - Anywhere (4G / Mobile Data): Enter '{tunnel_url}/api' in AgriAI Settings")
    print(f"  - On Same Wi-Fi Network:      Enter 'http://{local_ip}:{port}/api' in AgriAI Settings")
    print("  - To test in Laptop Browser:  Open 'http://localhost:8000/docs'\n")

    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=port, reload=False)

if __name__ == "__main__":
    start_server()
