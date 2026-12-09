FROM ruby:3.4.13-slim-trixie

RUN apt-get update -qq \
  && apt-get install -y --no-install-recommends build-essential git libpq-dev libyaml-dev \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /poc/concierge

COPY .ruby-version Gemfile Gemfile.lock ./
RUN bundle install

ENTRYPOINT ["bin/avvia"]
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
