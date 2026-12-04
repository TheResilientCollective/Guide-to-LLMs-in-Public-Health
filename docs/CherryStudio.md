# Cherry Studio

> **WARNING:** Cherry Studio is a fantastic tool that just works out of the box, but it doesn't prevent you from doing insecure things — like adding potentially malicious plugins (MCPs). MCP (Model Context Protocol) is extremely powerful and the most dangerous part of this process. Some MCPs run locally on your computer and are safe, but others run on someone else's server and can hijack your LLM or make it leak sensitive data. There's nothing stopping users from adding a malicious or insecure MCP. See [WARNING: MCP](#warning-mcp) for details.

[Cherry Studio](https://todo.com) is an application for chatting with LLMs.

## Setup

![Cherry - Welcome to Cherry Studio.png](./.attachments/Cherry - Welcome to Cherry Studio.png)

Click "Set up another provider"

![Cherry - Choose a Provider.png](./.attachments/Cherry - Choose a Provider.png)
Select whichever Cloud Service Provider you are using

| Azure | AWS | GCP | Ollama / Open WebUI | Ollama (local) | vLLM |
| --- | --- | --- | --- | --- | --- |
| [Azure](#Azure) | [AWS](#AWS) | [Google Cloud Platform (GCP)](#GCP) | [Open WebUI and Ollama](#Open WebUI and Ollama) | ... | ... |

### Azure
![Cherry - Azure.png](./.attachments/Cherry - Azure.png)
API Key:
API Host:
API Version:

Click "Sync models"
Then select the model you want to use (e.g. "Gemma4:xxxb")

### AWS


### GCP

### Ollama
![Cherry - ollama.png](./.attachments/Cherry - ollama.png)
1. If ollama is running on your computer, jump to step 4.
2. Get API key from Open WebUI
    1. ...
    2. ...
3. Enter the url of Open WebUI
    1. ...
4. Click "sync models" ![Cherry - Ollama Models.png](./.attachments/Cherry - Ollama Models.png)
5. Click "+" next to the models you want to use TODO: add link to choosign the right model
6. Click away from the sidebar ![Cherry - Ollama selected models.png](./.attachments/Cherry - Ollama selected models.png)
7. Click next and proceed to [Continue](#Continue)

### vLLM


## Continue

![Cherry - assign models to agents.png](./.attachments/Cherry - assign models to agents.png)
Default Assistant Model:
Quick Model:
Translate Model:
Then click "Get Started"

![Cherry - post setup.png](./.attachments/Cherry - post setup.png)

## Chat with Assistant

You can now ask questions and drop files into the chat without data being leaked to insecure locations
![Cherry - COVID case reports.png](./.attachments/Cherry - COVID case reports.png)


## Create Automations


## WARNING: MCP
MCP is both extremely powerful and the most dangerous part of this process. MCP stands for "Model Context Protocol" - it is a unified way for LLMs to use extra tools and extensions like creating Microsoft Word documents, or searching the web. Some MCPs run locally on your computer and are perfectly safe to use. Others, like searching the web, come with inherent risk that the LLM might post sensitive information. While this may seem unlikely, there are several websites that hide instructions meant to hijack you LLM and make it leak sensitive data. Additionally, there are MCPs that run on someone else's server that can also do this.

Employees need to be informed of this risk. A sensible policy on MCPs would be to have a list of approved MCPs that people can add to Cherry Studio. There's nothing stopping users from adding a malicious or insecure MCP.