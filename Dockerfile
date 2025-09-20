# Refer to the following link for REFramework's embedded Lua version:
# https://github.com/praydog/REFramework/tree/master/dependencies/lua
FROM nickblah/lua:5.4.3-luarocks-buster

WORKDIR /app
COPY . .

RUN apt-get update
RUN apt-get install -y build-essential

RUN curl -L https://github.com/LuaLS/lua-language-server/releases/download/3.14.0/lua-language-server-3.14.0-linux-x64.tar.gz > /tmp/lua-language-server.tar.gz
RUN mkdir -p ~/.local/share/lua-language-server
RUN tar --extract --file /tmp/lua-language-server.tar.gz -av -C ~/.local/share/lua-language-server
RUN ln -s ~/.local/share/lua-language-server/bin/lua-language-server /usr/bin/lua-language-server

RUN luarocks install busted

COPY --from=johnnymorganz/stylua:2.0.2 /stylua /usr/bin/stylua