Should the AWS/Azure/GCP workflows all also create a VM/container that runs Open WebUI?

Then create an admin user and set permissions to white list MCPs and manage web search.

ollama (server), vllm (server), AWS, Azure, GCP, other CSP would all create a VM or docker container with Open WebUI. They all become exactly the same.

The potential downside is making sure the Open WebUI now configures document parsers correctly by default.

Cherry Studio is very nice in that it just works out of the box. But it's insecure.

I also need to test out AnythingLLM, though I imagine it will have the same problem where any admin configuration will have to be done through a sever of some sort.

What do we do for people running everything locally on their machine?

- just download CherryStudio and let it decide which model to use?
- just download OpenWebUI and let it decide which model to use?
- Download OpenWebUI desktop and ollama?
