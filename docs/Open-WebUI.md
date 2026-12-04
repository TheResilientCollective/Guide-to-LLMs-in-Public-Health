# Open WebUI

This document assumes

- you have a server running somewhere (in the cloud, on your own infrastructure, or just a designated computer)
- you are able to access the server over a command line.
- you have ollama/vLLM/kubernetes setup
- you have the IP address or URL of the server

All of the following instructions (unless otherwise specified) will run on that server.

This document handles:

- Installing and setting up Open WebUI
- Adding security settings
- Giving other people access to Open WebUI
- Using the interface

---

Open WebUI is an application for interacting with LLMs. It handles document parsing, images, tools, and more. It also has permissions controls to make sure various users can't do something insecure.

## Server Setup

Open your web browser and paste in the url where your server is running (TODO make more explicit)
![OpenWebUI - Start.png](./.attachments/OpenWebUI - Start.png)

![Open WebUI - Get started with Open WebUI.png](./.attachments/Open WebUI - Get started with Open WebUI.png)
Create and _admin_ account - this will be different from the account that you and others will use day-to-day. This account will make sure you and other people don't accidentally do something insecure.

---

---

---

# Saving this for later. Probably will delete

## Desktop Setup

[Download here](https://github.com/open-webui/desktop/releases/latest) or clicking the direct links in the table below

|     | Windows                    | Mac                  | Linux              |
| --- | -------------------------- | -------------------- | ------------------ |
| ARM | open-webui-arm64-setup.exe | open-webui-arm64.dmg | open-webui.flatpak |
| x86 | open-webui-x64-setup.exe   | open-webui-x64.dmg   | open-webui.flatpak |

![OpenWebUI - Start.png](./.attachments/OpenWebUI - Start.png)
**Don't click "Get Started" yet**
Go into Settings - it's tucked away in the corner.
TODO: this doesn't give an option for connecting to a different Open WebUI server.

The Desktop Application is going to be for super small teams that won't host an Open WebUI server on their own? Or should we still make them host an Open WebUI server and create an admin account?
