require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get'/todos' do
      @todos = db.execute('SELECT * FROM todos')
      erb(:'todos/index')
    end

    get'/todos/new' do
      erb(:'todos/new')
    end

    post'/todos' do
      todo_name = params["todo_name"]
      todo_desc = params["todo_description"]
      db.execute('INSERT INTO todos (name, description) VALUES (?,?)',
      [todo_name, todo_desc])
      redirect("/todos")
    end

    post '/todos/:id/delete' do | id |
      db.execute("DELETE FROM todos WHERE id=?", id)
      redirect("/todos")
    end

    get '/todos/:id' do | id |
      @todo = db.execute('SELECT * FROM todos WHERE id=?', id).first
      erb(:"todos/show")
    end

    get '/todos/:id/edit' do | id |
      @todo = db.execute('SELECT * FROM todos WHERE id=?', id).first
      erb(:"todos/edit")
    end

    post '/todos/:id/update' do | id |
      todo_name = params["todo_name"]
      todo_desc = params["todo_description"]

      db.execute("UPDATE todos
        SET name =?, description=? WHERE id =?", [todo_name, todo_desc, id])
        redirect("/todos")
      end
end
