# lock '~> 3.14.1'

set :application, 'gcda-accounting-api'
set :repo_url, 'git@github.com:sitinuraisah323/gcda-accounting-api.git'
set :deploy_to, '/home/aisyaerb/apps/gcda-accounting-api'
append :linked_files, 'config/master.key', 'config/database.yml', '.env'
set :keep_releases, 5
set :rbenv_type, :user # or :system, or :fullstaq (for Fullstaq Ruby), depends on your rbenv setup
set :rbenv_ruby, '2.6.4'

namespace :puma do
  desc 'Create Directories for Puma Pids and Socket'
  task :make_dirs do
    on roles(:app) do
      execute "mkdir #{shared_path}/tmp/sockets -p"
      execute "mkdir #{shared_path}/tmp/pids -p"
    end
  end

  before :start, :make_dirs
end

namespace :deploy do
  desc 'Initial Deploy'
  task :initial do
    on roles(:app) do
      before 'deploy:restart', 'puma:start'
      invoke 'deploy'
    end
  end

  desc 'Restart application'
  task :restart do
    on roles(:app), in: :sequence, wait: 5 do
      invoke 'puma:restart'
    end
  end
end

namespace :sneakers do
  desc 'Update the system rules '
  task :run do
    on roles(:app) do
      within release_path do
        with rails_env: fetch(:rails_env) do
          execute "kill -9 $(ps aux | grep gcda-accounting-api/shared/bundle | awk '{print $2}')"
          execute :rake, 'sneakers:run'
        end
      end
    end
  end
end

namespace :accrual do
  desc 'Do Accrual'
  task :create do
    on roles(:app) do
      within release_path do
        with rails_env: fetch(:rails_env) do
          execute :rake, 'accrual:create'
        end
      end
    end
  end
end

namespace :account do
  desc 'Convert Account'
  task :convert do
    on roles(:app) do
      within release_path do
        with rails_env: fetch(:rails_env) do
          execute :rake, 'account:convert'
        end
      end
    end
  end

  desc 'Mark Entry'
  task :mark do
    on roles(:app) do
      within release_path do
        with rails_env: fetch(:rails_env) do
          execute :rake, 'account:mark'
        end
      end
    end
  end
end

after 'deploy:published', 'sneakers:run'
