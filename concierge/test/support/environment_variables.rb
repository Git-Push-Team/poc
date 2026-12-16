# Chi lancia i test può avere un file .env con chiavi vere: ogni test che dipende
# dalla configurazione dichiara la propria.
module EnvironmentVariables
  private

  def with_env(values)
    before = ENV.to_h.slice(*values.keys)
    ENV.update(values)
    yield
  ensure
    values.each_key { |name| ENV[name] = before[name] }
  end
end
