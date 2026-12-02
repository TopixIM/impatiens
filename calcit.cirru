
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |cumulo-reel.calcit/ |respo-markdown.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/ClientOp
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :native) (:reload-fn 'app.server/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ [] |recollect/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |calcit.std/ |calcit-wss/
      :type-slots $ {}
  :files $ {}
    'app.browser $ %{} 'FileEntry
      :defs $ {} $ 'event-value
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn event-value (event) (respo.core/event-value event)
          :examples $ []
          :schema $ quote $ Fn respo.schema/RespoEvent (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.browser
          :require (js-ffi.browser :as browser) (js-ffi.shared :as host)
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*drafts $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *drafts
            schema/Drafts :login (schema/LoginState :username | :password |) :chatroom $ schema/DraftState :draft |
          :examples $ []
          :schema $ quote $ Ref schema/Drafts
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store None
          :examples $ []
          :schema $ quote $ Ref (Option schema/Store)
        '*wire-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *wire-store None
          :examples $ []
          :schema $ quote $ Ref (Option Dynamic)
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! () (reset! *wire-store None) (reset! *store None)
            let
                opened $ fn (event) (simulate-login!) &unit
                closed $ fn (event) (reset! *wire-store None) (reset! *store None) (host/console-error! |Lost-connection) &unit
              ws-edn.client/ws-connect-typed! (connection-url)
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper $ {}
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error None :on-data $ Some on-server-data
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'connection-url $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connection-url ()
            let
                location $ browser/location-host
                query $ host/search-params-create $ .-search location
                server-host $ .unwrap-or (host/search-params-get query |host) (.-hostname location)
                server-port $ .unwrap-or (host/search-params-get query |port)
                  str $ :port config/site
              str |ws:// server-host |: server-port
          :examples $ []
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (action)
            match action
              (app.schema/DraftOp local)
                match local
                  (:login state)
                    reset! *drafts $ assoc @*drafts :login state
                  (:chatroom state)
                    reset! *drafts $ assoc @*drafts :chatroom state
              (app.schema/Op remote)
                match remote
                  (:effect/connect) (connect!)
                  _ $ ws-send! $ schema/encode-op remote
            , &unit
          :examples $ []
          :schema $ quote $ Fn *dispatch-op (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            render-app!
            connect!
            add-watch! *store :changes $ fn (store previous) (render-app!)
            add-watch! *drafts :changes $ fn (states previous) (render-app!)
            on-page-touch $ fn () $ match @*store
              (:none) (connect!)
              (:some store) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            .unwrap $ dom/query-selector |.app
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement)
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (data)
            try
              if (enum? data)
                match data
                  (:patch raw-changes)
                    let
                        changes $ decode-changes raw-changes
                        result $ try-patch-twig (.unwrap-or @*wire-store nil) changes
                      match result
                        (:ok candidate)
                          let
                              decoded $ schema/decode-store candidate
                            reset! *wire-store $ Some candidate
                            reset! *store $ Some decoded
                        (:err error)
                          raise $ patch-error-message error
                  _ $ raise |Unsupported-server-message
                raise |Expected-server-message-enum
              fn (error)
                host/console-error! $ str |Rejected-server-patch: error
                hud! |error error
            , &unit
          :examples $ []
          :schema $ quote $ Fn Raw (-> Unit) (:generics Raw) (:features :js-ffi :state) (:open :decode)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if
              or (js-present? client-errors) (js-present? server-errors)
              hud! |error $ str client-errors &newline server-errors
              do (hud! |inactive nil) (remove-watch! *store :changes) (remove-watch! *drafts :changes) (clear-cache!) (render-app!)
                add-watch! *store :changes $ fn (store previous) (render-app!)
                add-watch! *drafts :changes $ fn (states previous) (render-app!)
                println |Code-updated
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*drafts @*store
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              browser/storage-get $ :storage-key config/site
              (:none) &unit
              (:some content)
                try
                  ws-send! $ schema/encode-op $ schema/Op :user/log-in
                    schema/decode-credentials $ parse-cirru-edn content
                  fn (error)
                    host/console-error! $ str |Invalid-saved-login: error
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            respo.core :refer $ render-with! clear-cache!
            respo.ffi.browser :as dom
            app.comp.container :refer $ comp-container
            app.schema :as schema
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            recollect.patch :refer $ try-patch-twig patch-error-message
            recollect.schema :refer $ decode-changes
            cumulo-util.core :refer $ on-page-touch
            js-ffi.browser :as browser
            js-ffi.shared :as host
            |bottom-tip :default hud!
            |./calcit.build-errors :default client-errors
            |../js-out/calcit.build-errors :default server-errors
    'app.comp.chatroom $ %{} 'FileEntry
      :defs $ {}
        'chunk-clear-tool $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def chunk-clear-tool
            div
              {} $ :style ui/row-parted
              span $ {}
              span $ {}
                :style $ {}
                  :color $ hsl 100 80 35
                  :font-family ui/font-fancy
                  :cursor :pointer
                  :font-size 12
                :inner-text "|阅后即焚"
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/ClientOp $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :message/clear
          :examples $ []
          :schema $ quote respo.schema/Element
        'chunk-no-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def chunk-no-message
            <> "|No messages yet..." $ {} (:font-family ui/font-fancy) (:font-weight 300) (:font-size 32)
              :color $ hsl 0 0 60
              :margin-bottom 8
          :examples $ []
          :schema $ quote respo.schema/Element
        'comp-chatroom $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-chatroom (state router-data user-id)
            let
                message-dict $ :messages router-data
                user-dict $ :users router-data
              div
                {} $ :style $ merge ui/flex ui/column
                  {} (:padding 16) (:width 720)
                    :border $ str "|1px solid " $ hsl 0 0 96
                    :border-width "|0 1px 0 1px"
                    :background-color :white
                if (empty? message-dict) chunk-no-message $ comp-message-list message-dict user-dict user-id
                div
                  {} $ :style ui/row
                  input $ {}
                    :style $ merge ui/textarea ui/flex $ {} (:height 32) (:line-height |32px)
                    :placeholder |Message
                    :value $ :draft state
                    :on-input $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/ClientOp $ -> Unit
                        -> Unit
                      d! $ app.schema/DraftOp :chatroom $ assoc state :draft (adapter/event-value e)
                    :on-keydown $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/ClientOp $ -> Unit
                        -> Unit
                      if
                        = |Enter $ :key $ respo.core/keyboard-info e
                        do
                          d! $ app.schema/Op :message/send $ :draft state
                          d! $ app.schema/DraftOp :chatroom $ assoc state :draft |
                      , &unit
                  space-x 8
                  button
                    {} (:style style/button)
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/ClientOp $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :message/send $ :draft state
                        d! $ app.schema/DraftOp :chatroom $ assoc state :draft |
                    <> |Send
          :examples $ []
          :schema $ quote $ Fn app.schema/DraftState app.schema/ChatroomData (Option String) (-> respo.schema/Component)
        'comp-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-message (message username mine? followed?)
            div
              {} $ :style $ merge ui/row
                {} $ :align-items :center
                if mine?
                  {} $ :color $ hsl 0 0 70
                  {}
              div
                {} $ :style $ {} (:width 72) (:white-space :nowrap) (:overflow :hidden) (:text-overflow :ellipsis) (:flex-shrink 0) (:text-align :right)
                if followed? None $ Some $ <> (str username |:)
              space-x 8
              <> (:text message) ui/flex
              space-x 8
              <>
                format-message-time $ :time message
                {}
                  :color $ hsl 0 0 80
                  :font-size 10
                  :vertical-align :middle
          :examples $ []
          :schema $ quote $ Fn app.schema/ChatMessage String Bool Bool (-> respo.schema/Component)
        'comp-message-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-message-list (message-dict user-dict user-id)
            let
                messages $ sort
                  map-list-kv message-dict $ fn (id message) message
                  fn (a b)
                    &compare (:time a) (:time b)
              div
                {} $ :style $ merge ui/flex
                  {} (:overflow :auto) (:padding-bottom 160)
                list-> ({})
                  map-indexed messages $ fn (idx message)
                    let
                        author-id $ :user-id message
                        username $ match author-id
                          (:none) |
                          (:some id)
                            match (get user-dict id)
                              (:none) |
                              (:some user) (:name user)
                        followed? $ if (> idx 0)
                          = author-id $ :user-id $ .unwrap
                            nth messages $ dec idx
                          , false
                      [] (:id message)
                        comp-message message username (= user-id author-id) followed?
                , chunk-clear-tool
          :examples $ []
          :schema $ quote $ Fn (Map String app.schema/ChatMessage) (Map String app.schema/UserView) (Option String) (-> respo.schema/Component)
        'format-message-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-message-time (time) (raise "|JavaScript-only Luxon adapter")
          :examples $ []
          :ffi $ {} (:target :browser)
            :js $ {}
              :inline "|(time) => { const date = luxon.DateTime.fromMillis(time); return date.toFormat(luxon.DateTime.local().hasSame(date, 'day') ? 'HH:mm' : 'MM-dd HH:mm'); }"
              :modules $ {} $ :luxon |luxon
          :schema $ quote $ Fn Number (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.chatroom
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp list-> <> span div input button
            respo.comp.space :refer $ space-x
            app.style :as style
            app.browser :as adapter
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (drafts maybe-store)
            match maybe-store
              (:none) (comp-offline)
              (:some store)
                div
                  {} $ :style $ merge ui/global ui/fullscreen ui/center
                    {} $ :background-color $ hsl 0 0 94
                  comp-header $ :logged-in? store
                  match (:user store)
                    (:none)
                      comp-login $ :login drafts
                    (:some user)
                      match (:router store)
                        (:none) (<> "|Missing route")
                        (:some router)
                          match (:name router)
                            :profile $ comp-profile user
                            :chatroom $ comp-chatroom (:chatroom drafts) (:data router)
                              :user-id $ :session store
                            _ $ <> $ str "|Unknown route: " (:name router)
                  comp-messages
                    filter-map-kv
                      :messages $ :session store
                      fn (id message)
                        MapEntryDecision :keep id $ {}
                          :id $ :id message
                          :text $ :text message
                    {}
                    fn (info d!)
                      d! $ app.schema/Op :session/remove-message $ decode-map-as
                        .unwrap $ get info :id
                        , 'String
                  title $ {} $ :inner-text (:title config/site)
                  if dev?
                    Some $ comp-dev-reel $ :reel-length store
                    , None
                  if dev?
                    Some $ comp-inspect |Router (:user store) style-debugger
                    , None
          :examples $ []
          :schema $ quote $ Fn app.schema/Drafts (Option app.schema/Store) (-> respo.schema/Component) (:features :state)
        'comp-dev-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-dev-reel (size)
            div
              {} $ :class-name css-reel
              <> $ str "|Length: " size
              space-x 8
              span $ {} (:inner-text |Reset) (:class-name css-click)
                :on-click $ fn (_event d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/ClientOp $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :reel/reset
              space-x 8
              span $ {} (:inner-text |Merge) (:class-name css-click)
                :on-click $ fn (_event d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/ClientOp $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :reel/merge
              space-x 8
              span $ {} (:inner-text |Persist) (:class-name css-click)
                :on-click $ fn (_event d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/ClientOp $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :effect/persist
          :examples $ []
          :schema $ quote $ Fn Number (-> respo.schema/Component)
        'comp-offline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-offline ()
            div
              {} $ :style $ merge ui/global ui/fullscreen ui/center
              span
                {}
                  :style $ {} $ :cursor :pointer
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :effect/connect
                <> "|No connection!" style-alert
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'style-alert $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-alert
            {} (:font-family "|Josefin Sans") (:font-weight 100) (:font-size 40)
          :examples $ []
          :schema $ quote $ Map Tag respo.schema/CssValue
        'style-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-body
            {} $ :padding "|8px 16px"
          :examples $ []
          :schema $ quote $ Map Tag String
        'style-debugger $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-debugger
            {} (:bottom 0) (:left 0) (:max-width |100%)
          :examples $ []
          :schema $ quote $ Map Tag respo.schema/CssValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> div span button title
            respo.comp.inspect :refer $ comp-inspect
            respo.comp.space :refer $ space-x
            app.comp.header :refer $ comp-header
            app.comp.profile :refer $ comp-profile
            app.comp.login :refer $ comp-login
            respo-message.comp.messages :refer $ comp-messages
            cumulo-reel.comp.reel :refer $ css-reel css-click
            app.comp.chatroom :refer $ comp-chatroom
            app.config :refer $ dev?
            app.config :as config
    'app.comp.header $ %{} 'FileEntry
      :defs $ {}
        'comp-header $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-header (logged-in?)
            div
              {} $ :style $ merge ui/row-center style-header
              div
                {} (:on-click on-home) (:style style-logo)
                <> |Impatiens
              div
                {} (:style style-pointer) (:on-click on-profile)
                <> $ if logged-in? |Me |Guest
          :examples $ []
          :schema $ quote $ Fn Bool (-> respo.schema/Component)
        'on-home $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-home (e dispatch!)
            dispatch! $ app.schema/Op :router/change $ assoc schema/router :name :chatroom
          :examples $ []
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn schema/ClientOp $ -> Unit
            -> Unit
        'on-profile $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-profile (e dispatch!)
            dispatch! $ app.schema/Op :router/change $ assoc schema/router :name :profile
          :examples $ []
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn schema/ClientOp $ -> Unit
            -> Unit
        'style-header $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-header
            {} (:height 28) (:justify-content :space-between) (:padding "|0 16px") (:font-size 14) (:flex-shrink 0)
              :border-bottom $ str "|1px solid " $ hsl 0 0 0
              :width |100%
              :background-color :white
              :font-family ui/font-fancy
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'style-logo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-logo
            {} $ :cursor :pointer
          :examples $ []
          :schema $ quote $ Map Tag Tag
        'style-pointer $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-pointer
            {} $ :cursor |pointer
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.header
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> span div
            app.schema :as schema
            app.browser :as adapter
    'app.comp.login $ %{} 'FileEntry
      :defs $ {}
        'comp-login $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-login (state)
            div
              {} $ :style $ merge ui/flex ui/center
              div
                {} $ :style $ {} (:font-size 40) (:margin-bottom 20) (:font-weight 100) (:font-family ui/font-fancy)
                comp-md-block "|Impatiens is a tiny chatroom." $ {}
              div
                {} $ :style $ {}
                div ({})
                  input $ {} (:placeholder |Username)
                    :value $ :username state
                    :style ui/input
                    :on-input $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/ClientOp $ -> Unit
                        -> Unit
                      d! $ app.schema/DraftOp :login $ assoc state :username (adapter/event-value e)
              space-y 8
              div
                {} $ :style $ {}
                button $ {} (:inner-text "|Sign up")
                  :style $ merge style/button
                  :on-click $ on-submit (:username state) (:password state) true
                space-x 8
                button $ {} (:inner-text "|Sign in")
                  :style $ merge style/button
                  :on-click $ on-submit (:username state) (:password state) false
          :examples $ []
          :schema $ quote $ Fn app.schema/LoginState (-> respo.schema/Component) (:features :state)
        'on-submit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-submit (username password signup?)
            fn (event dispatch!)
              hint-fn $ Fn respo.schema/RespoEvent
                Fn app.schema/ClientOp $ -> Unit
                -> Unit
              let
                  credentials $ app.schema/Credentials :username username :password password
                dispatch! $ if signup? (app.schema/Op :user/sign-up credentials) (app.schema/Op :user/log-in credentials)
              browser/storage-set! (:storage-key config/site)
                format-cirru-edn $ [] username password
          :examples $ []
          :schema $ quote $ Fn String String Bool
            -> $ Fn respo.schema/RespoEvent
              Fn app.schema/ClientOp $ -> Unit
              -> Unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.login
          :require
            respo.core :refer $ defcomp <> div input button span
            respo.comp.space :refer $ space-x space-y
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            respo-md.comp.md :refer $ comp-md-block
            app.style :as style
            app.browser :as adapter
            app.config :as config
            js-ffi.browser :as browser
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {}
        'comp-profile $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user)
            div
              {} $ :style $ merge ui/flex
                {} $ :padding 16
              div ({})
                <> $ str "|Hello! " $ :name user
              space-y 40
              div ({})
                button
                  {} (:style style/button) (:on-click on-log-out)
                  <> "|Log out"
          :examples $ []
          :schema $ quote $ Fn schema/UserView (-> respo.schema/Component)
        'on-log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-log-out (e dispatch!)
            dispatch! $ app.schema/Op :user/log-out
            browser/storage-remove! $ :storage-key config/site
          :examples $ []
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn schema/ClientOp $ -> Unit
            -> Unit
        'style-trigger $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-trigger
            {} (:font-size 14) (:cursor :pointer)
              :background-color $ hsl 200 80 50
              :color :white
              :padding "|0 8px"
          :examples $ []
          :schema $ quote $ Map Tag respo.schema/CssValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.profile
          :require
            respo-ui.core :refer $ hsl
            app.schema :as schema
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> span button div a
            respo.comp.space :refer $ space-y
            app.style :as style
            app.browser :as adapter
            app.config :as config
            js-ffi.browser :as browser
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            schema/Site :storage-key |impatiens :storage-file |impatiens.cirru :port 11001 :title |Impatiens :icon |http://cdn.tiye.me/logo/impatiens.png :dev-ui |http://localhost:8100/main.css :release-ui |http://cdn.tiye.me/favored-fonts/main.css :cdn-url |http://cdn.tiye.me/impatiens/ :cdn-folder |tiye.me:cdn/impatiens :upload-folder |tiye.me:repo/TopixIM/impatiens/ :server-folder |tiye.me:servers/impatiens :theme |#eeeeff
          :examples $ []
          :schema $ quote schema/Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
          :require $ app.schema :as schema
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'ChatMessage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ChatMessage (:id String) (:text String) (:time Number)
            :user-id $ Option String
          :examples $ []
          :schema $ quote StructDef
        'ChatroomData $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ChatroomData
            :users $ Map String app.schema/UserView
            :messages $ Map String app.schema/ChatMessage
          :examples $ []
          :schema $ quote StructDef
        'ClientOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ClientOp Op DraftOp
          :examples $ []
          :schema $ quote UnionDef
        'Credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Credentials (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'Db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Db
            :sessions $ Map Number app.schema/Session
            :users $ Map String app.schema/User
            :messages $ Map String app.schema/ChatMessage
          :examples $ []
          :schema $ quote StructDef
        'DraftOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum DraftOp (:login app.schema/LoginState) (:chatroom app.schema/DraftState)
          :examples $ []
          :schema $ quote EnumDef
        'DraftState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DraftState (:draft String)
          :examples $ []
          :schema $ quote StructDef
        'Drafts $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Drafts (:login app.schema/LoginState) (:chatroom app.schema/DraftState)
          :examples $ []
          :schema $ quote StructDef
        'LoginState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LoginState (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'Message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Message (:id String) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op (:session/connect) (:session/disconnect) (:session/remove-message String) (:user/log-in app.schema/Credentials) (:user/sign-up app.schema/Credentials) (:user/log-out) (:router/change app.schema/Router) (:message/send String) (:message/clear)
            :states (List Dynamic) Dynamic
            :effect/connect
            :reel/reset
            :reel/merge
            :effect/persist
          :examples $ []
          :schema $ quote EnumDef
        'Router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Router (:name Tag)
            :title $ Option String
            :data Dynamic
            :router Dynamic
          :examples $ []
          :schema $ quote StructDef
        'RouterView $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RouterView (:name Tag) (:data app.schema/ChatroomData)
          :examples $ []
          :schema $ quote StructDef
        'Session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Session (:id Number)
            :user-id $ Option String
            :nickname $ Option String
            :router app.schema/Router
            :messages $ Map String app.schema/Message
          :examples $ []
          :schema $ quote StructDef
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Site (:storage-key String) (:storage-file String) (:port Number) (:title String) (:icon String) (:dev-ui String) (:release-ui String) (:cdn-url String) (:cdn-folder String) (:upload-folder String) (:server-folder String) (:theme String)
          :examples $ []
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store (:logged-in? Bool) (:session app.schema/Session) (:reel-length Number)
            :user $ Option app.schema/UserView
            :router $ Option app.schema/RouterView
            :count-sessions Number
          :examples $ []
          :schema $ quote StructDef
        'User $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct User (:id String) (:name String)
            :nickname $ Option String
            :avatar $ Option String
            :password String
          :examples $ []
          :schema $ quote StructDef
        'UserView $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct UserView (:id String) (:name String)
            :nickname $ Option String
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'data-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn data-map (raw)
            if (struct? raw)
              decode-map-as (&struct:to-map raw) (Map Tag Dynamic)
              decode-map-as raw $ Map Tag Dynamic
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map Tag Dynamic
            :generics Input
            :open :decode
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            Db :sessions ({}) :users ({}) :messages $ {}
          :examples $ []
          :schema $ quote Db
        'decode-chat-messages $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-chat-messages (raw)
            filter-map-kv
              decode-map-as raw $ Map String Dynamic
              fn (id message)
                MapEntryDecision :keep id $ normalize-message message
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map String ChatMessage
            :generics Input
        'decode-credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-credentials (raw)
            let
                credentials $ decode-map-as raw $ Tuple String String
              let[] (username password) credentials $ Credentials :username username :password password
          :examples $ []
          :schema $ quote $ Fn Input (-> Credentials) (:generics Input)
        'decode-database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-database (raw)
            let
                data $ merge
                  {}
                    :sessions $ {}
                    :users $ {}
                    :messages $ {}
                  data-map raw
                sessions $ decode-map-as
                  .unwrap $ get data :sessions
                  Map Number Dynamic
                users $ decode-map-as
                  .unwrap $ get data :users
                  Map String Dynamic
                normalized $ -> data
                  assoc :sessions $ filter-map-kv sessions $ fn (id value)
                    MapEntryDecision :keep id $ normalize-session value
                  assoc :users $ filter-map-kv users $ fn (id value)
                    MapEntryDecision :keep id $ decode-user value
                  assoc :messages $ decode-chat-messages $ .unwrap (get data :messages)
              decode-map-as normalized 'app.schema/Db
          :examples $ []
          :schema $ quote $ Fn Input (-> Db) (:generics Input)
          :tests $ []
            %{} 'TestEntry (:name |legacy-map-with-optional-chat-author)
              :code $ quote $ let
                  db $ decode-database $ {}
                    :users $ {} $ |u
                      {} (:id |u) (:name |Ada) (:password |hash) (:nickname nil) (:avatar nil)
                    :sessions $ {}
                    :messages $ {} $ |t
                      {} (:id |t) (:time 1000) (:text |first) (:user-id nil)
                  user $ .unwrap $ get (:users db) |u
                  timedrop-value $ .unwrap $ get (:messages db) |t
                assert= None $ :avatar user
                assert= None $ :nickname user
                assert= |Ada $ :name user
                assert= 1000 $ :time timedrop-value
                assert= |first $ :text timedrop-value
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |reject-malformed-message-time)
              :code $ quote $ assert= true
                try
                  do
                    decode-database $ {} $ :messages
                      {} $ |t $ {} (:id |t) (:time |bad) (:text |first)
                    , false
                  fn (error) true
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |nominal-archive-roundtrip-keeps-optional-author)
              :code $ quote $ let
                  original $ decode-database $ {}
                    :users $ {} $ |u
                      {} (:id |u) (:name |Ada) (:password |hash) (:nickname nil) (:avatar nil)
                    :messages $ {}
                      |m $ {} (:id |m) (:text "|hello 🌸") (:time 1000) (:user-id |u)
                      |g $ {} (:id |g) (:text |guest) (:time 1001) (:user-id nil)
                  recovered $ decode-database $ parse-cirru-edn (format-cirru-edn original)
                assert= original recovered
                assert= (Some |u)
                  :user-id $ .unwrap $ get (:messages recovered) |m
                assert= None $ :user-id $ .unwrap
                  get (:messages recovered) |g
                assert= true $ try
                  do
                    decode-database $ {} $ :unknown |must-not-silently-drop
                    , false
                  fn (error) true
              :tags $ #{} :migration :unit
        'decode-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-op (raw)
            if (enum? raw)
              match raw
                (:message/send text)
                  Op :message/send $ decode-map-as text 'String
                (:message/clear) (Op :message/clear)
                (:session/connect) (Op :session/connect)
                (:session/disconnect) (Op :session/disconnect)
                (:session/remove-message payload)
                  Op :session/remove-message $ if (string? payload) payload $ decode-map-as
                    .unwrap $ get
                      decode-map-as payload $ Map Tag Dynamic
                      , :id
                    , 'String
                (:user/log-in credentials)
                  Op :user/log-in $ decode-credentials credentials
                (:user/sign-up credentials)
                  Op :user/sign-up $ decode-credentials credentials
                (:user/log-out) (Op :user/log-out)
                (:router/change route)
                  Op :router/change $ decode-router route
                (:states cursor state)
                  Op :states
                    decode-map-as cursor $ List Dynamic
                    , state
                (:effect/connect) (Op :effect/connect)
                (:reel/reset) (Op :reel/reset)
                (:reel/merge) (Op :reel/merge)
                (:effect/persist) (Op :effect/persist)
                _ $ raise "|Unsupported operation"
              raise "|Expected operation enum"
          :examples $ []
          :schema $ quote $ Fn Input (-> Op) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |checked-chat-operation-roundtrip)
            :code $ quote $ let
                typed $ Op :message/send "|hello 🌸"
              assert= (:: :message/send "|hello 🌸") (encode-op typed)
              assert= typed $ decode-op $ parse-cirru-edn
                format-cirru-edn $ encode-op typed
              assert= (Op :message/clear)
                decode-op $ :: :message/clear
              assert= true $ try
                do
                  decode-op $ :: :user/log-in $ [] |Ada
                  , false
                fn (error) true
              assert=
                :: :user/log-in $ [] |fixture-user |fixture-pass
                encode-op $ decode-op $ parse-cirru-edn
                  format-cirru-edn $ :: :user/log-in $ [] |fixture-user |fixture-pass
              assert=
                :: :user/sign-up $ [] |fixture-user |fixture-pass
                encode-op $ decode-op $ parse-cirru-edn
                  format-cirru-edn $ :: :user/sign-up $ [] |fixture-user |fixture-pass
            :tags $ #{} :migration :unit
        'decode-optional-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-optional-string (raw)
            if (nil? raw) None $ if (enum? raw)
              match raw
                (:none) None
                (:some value)
                  Some $ decode-map-as value 'String
                _ $ raise |Invalid-optional-string
              Some $ decode-map-as raw 'String
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option String
            :generics Input
            :open :decode
        'decode-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-router (raw)
            let
                data $ merge
                  {} (:name :chatroom) (:data nil) (:router nil)
                  data-map raw
              decode-map-as (without-legacy-nil data :title) 'app.schema/Router
          :examples $ []
          :schema $ quote $ Fn Input (-> Router) (:generics Input)
        'decode-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-store (raw)
            let
                data $ data-map raw
                normalized $ -> data
                  assoc :session $ normalize-session $ .unwrap (get data :session)
                  assoc :user $ normalize-optional-user $ .unwrap (get data :user)
                  assoc :router $ normalize-optional-router-view $ .unwrap (get data :router)
              decode-map-as normalized 'app.schema/Store
          :examples $ []
          :schema $ quote $ Fn Input (-> Store) (:generics Input)
          :tests $ [] $ %{} 'TestEntry (:name |serialized-nominal-patch-keeps-chat-store)
            :code $ quote $ let
                guest $ assoc session :id 7
                before $ Store :logged-in? false :session guest :reel-length 0 :user None :router None :count-sessions 1
                user $ UserView :id |u :name |Ada :nickname None :avatar None
                message $ ChatMessage :id |m :text "|hello 🌸" :time 1000 :user-id $ Some |u
                payload $ ChatroomData :users
                  {} $ |u user
                  , :messages $ {} (|m message)
                route $ RouterView :name :chatroom :data payload
                after $ Store :logged-in? true :session
                  assoc guest :user-id $ Some |u
                  , :reel-length 1 :user (Some user) :router (Some route) :count-sessions 1
                changes $ diff-twig before after $ {} (:key :id)
                wire-before $ parse-cirru-edn $ format-cirru-edn before
                wire-changes $ decode-changes $ parse-cirru-edn (format-cirru-edn changes)
                recovered $ match (try-patch-twig wire-before wire-changes)
                  (:ok value) (decode-store value)
                  (:err error)
                    raise $ patch-error-message error
              assert= before $ decode-store wire-before
              assert= after recovered
            :tags $ #{} :migration :unit
        'decode-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-user (raw)
            decode-map-as
              -> (data-map raw) (without-legacy-nil :nickname) (without-legacy-nil :avatar)
              , User
          :examples $ []
          :schema $ quote $ Fn Input (-> User) (:generics Input)
        'decode-user-view $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-user-view (raw)
            decode-map-as
              -> (data-map raw) (without-legacy-nil :nickname) (without-legacy-nil :avatar)
              , UserView
          :examples $ []
          :schema $ quote $ Fn Input (-> UserView) (:generics Input)
        'encode-op $ %{} 'CodeEntry
          :doc "|Legacy WebSocket encoding intentionally produces anonymous Cirru EDN enum values."
          :code $ quote $ defn encode-op (op)
            match op
              (:message/send text) (:: :message/send text)
              (:message/clear) (:: :message/clear)
              (:session/connect) (:: :session/connect)
              (:session/disconnect) (:: :session/disconnect)
              (:session/remove-message id)
                :: :session/remove-message $ {} $ :id id
              (:user/log-in credentials)
                :: :user/log-in $ [] (:username credentials) (:password credentials)
              (:user/sign-up credentials)
                :: :user/sign-up $ [] (:username credentials) (:password credentials)
              (:user/log-out) (:: :user/log-out)
              (:router/change route)
                let
                    data $ {}
                      :name $ :name route
                      :data $ :data route
                      :router $ :router route
                  :: :router/change $ .fold (:title route)
                    fn () data
                    fn (title) (assoc data :title title)
              (:states cursor state) (:: :states cursor state)
              (:effect/connect) (:: :effect/connect)
              (:reel/reset) (:: :reel/reset)
              (:reel/merge) (:: :reel/merge)
              (:effect/persist) (:: :effect/persist)
          :examples $ []
          :schema $ quote $ Fn Op (-> AnyEnum) (:open :reflect)
        'normalize-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-message (raw)
            decode-map-as
              without-legacy-nil (data-map raw) :user-id
              , ChatMessage
          :examples $ []
          :schema $ quote $ Fn Input (-> ChatMessage) (:generics Input)
        'normalize-optional-router-view $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-optional-router-view (raw)
            if (nil? raw) None $ if (enum? raw)
              match raw
                (:none) None
                (:some value)
                  Some $ normalize-router-view value
                _ $ raise |Invalid-optional-router
              Some $ normalize-router-view raw
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option RouterView
            :generics Input
            :open :decode
        'normalize-optional-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-optional-user (raw)
            if (nil? raw) None $ if (enum? raw)
              match raw
                (:none) None
                (:some value)
                  Some $ decode-user-view value
                _ $ raise |Invalid-optional-user
              Some $ decode-user-view raw
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Option UserView
            :generics Input
            :open :decode
        'normalize-router-view $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-router-view (raw)
            let
                data $ data-map raw
                payload $ data-map $ .unwrap (get data :data)
                users $ decode-map-as
                  .unwrap $ get payload :users
                  Map String Dynamic
                messages $ decode-chat-messages $ .unwrap (get payload :messages)
                normalized $ -> payload
                  assoc :users $ filter-map-kv users $ fn (id user)
                    MapEntryDecision :keep id $ decode-user-view user
                  assoc :messages messages
              decode-map-as
                assoc data :data $ decode-map-as normalized ChatroomData
                , RouterView
          :examples $ []
          :schema $ quote $ Fn Input (-> RouterView) (:generics Input)
        'normalize-session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-session (raw)
            let
                data $ data-map raw
                route $ .unwrap-or (get data :router)
                  {} $ :name :chatroom
              decode-map-as
                -> data (without-legacy-nil :user-id) (without-legacy-nil :nickname)
                  assoc :router $ decode-router route
                  assoc :messages $ filter-map-kv
                    decode-map-as
                      .unwrap-or (get data :messages) ({})
                      Map String Dynamic
                    fn (id message)
                      MapEntryDecision :keep id $ decode-map-as (data-map message) Message
                , Session
          :examples $ []
          :schema $ quote $ Fn Input (-> Session) (:generics Input)
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router
            Router :name :chatroom :title None :data nil :router nil
          :examples $ []
          :schema $ quote Router
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            Session :id 0 :user-id None :nickname None :router router :messages $ {}
          :examples $ []
          :schema $ quote Session
        'without-legacy-nil $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn without-legacy-nil (data key)
            match
              .and-then (get data key) decode-optional-string
              (:none) (dissoc data key)
              (:some value) (assoc data key value)
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Tag
            -> $ Map Tag Dynamic
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require
            recollect.diff :refer $ diff-twig
            recollect.patch :refer $ try-patch-twig patch-error-message
            recollect.schema :refer $ decode-changes
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number schema/Store)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db
            if (path-exists? storage-file)
              match
                .read-text $ FsPath :value storage-file
                (:ok content) (parse-database content)
                (:err message) (raise message)
              , schema/database
          :examples $ []
          :schema $ quote $ Ref schema/Db
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/Db)
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/Db)
        '*sync-pending? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *sync-pending? false
          :examples $ []
          :schema $ quote $ Ref Bool
        '*tasks $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *tasks ([])
          :examples $ []
          :schema $ quote $ Ref (List FfiTask)
        'changes-for $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn changes-for (old next)
            match old
              (:none)
                diff-twig nil next $ {} $ :key :id
              (:some previous)
                diff-twig previous next $ {} $ :key :id
          :examples $ []
          :schema $ quote $ Fn (Option schema/Store) schema/Store
            -> $ List recollect.schema/change-op
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            match op
              (:effect/persist)
                when config/dev? $ persist-db!
              _ $ when
                or config/dev? $ match op
                  (:reel/reset) false
                  (:reel/merge) false
                  _ true
                let
                    previous @*reel
                    op-id $ generate-id!
                    op-time $ get-timestamp $ get-time!
                    next $ reel-reducer previous updater op sid op-id op-time config/dev?
                  when config/dev? $ println |Dispatch! sid
                  reset! *reel $ match op
                    (:reel/reset)
                      assoc next :db $ assoc (:db next) :sessions $ :sessions (:db previous)
                    _ next
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op Number (-> Unit) (:features :io :state)
        'get-backup-path! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-backup-path! ()
            let
                now $ calcit.std.date/extract-time $ get-time!
              join-path calcit-dirname |backups
                str $ .unwrap $ get now :month
                str
                  .unwrap $ get now :day
                  , |-snapshot.cirru
          :examples $ []
          :schema $ quote $ Fn (-> String)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            identity @*reader-reel
            let
                port $ .fold (get-env |port)
                  fn () $ :port config/site
                  fn (raw)
                    .unwrap-or (parse-float raw) (:port config/site)
                server $ run-server! port
                render-timer $ set-interval! 200 $ fn () (render-loop!)
                persist-timer $ set-interval! 600000 $ fn () (persist-db!)
              reset! *tasks $ [] server render-timer persist-timer
              println "|Server started on port:" port
            on-control-c on-exit!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'on-exit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-exit! ()
            .foldl @*tasks &unit $ fn (acc task)
              hint-fn $ Fn Unit FfiTask $ -> Unit
              .cancel! task
            reset! *tasks $ []
            persist-db!
            quit! 0
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'parse-database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-database (content)
            schema/decode-database $ parse-cirru-edn content
          :examples $ []
          :schema $ quote $ Fn String (-> schema/Db)
        'parse-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-op (content)
            schema/decode-op $ parse-cirru-edn content
          :examples $ []
          :schema $ quote $ Fn String (-> schema/Op)
        'persist-db! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-db! ()
            let
                content $ format-cirru-edn $ assoc (:db @*reel) :sessions ({})
              check-write-file! storage-file content
              check-write-file! (get-backup-path!) content
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            when (not config/dev?) (raise |Reloading-only-happens-in-dev-mode)
            clear-twig-caches!
            reset! *reader-reel @*reel
            sync-clients! @*reader-reel
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! ()
            when
              or @*sync-pending? $ not $ identical? @*reader-reel @*reel
              reset! *sync-pending? false
              reset! *reader-reel @*reel
              sync-clients! @*reader-reel
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            wss-serve!
              {} $ :port port
              fn (data)
                match data
                  (:connect sid)
                    dispatch! (schema/Op :session/connect) sid
                  (:message sid content)
                    try
                      dispatch! (parse-op content) sid
                      fn (error) (eprintln |Rejected-client-operation sid error) &unit
                  (:disconnect sid)
                    do (swap! *client-caches dissoc sid)
                      dispatch! (schema/Op :session/disconnect) sid
                  (:blob sid payload) (eprintln |Unsupported-binary-message sid)
                , &unit
              .unwrap-or (get-env |IMPATIENS_BIND_ADDRESS) |0.0.0.0
          :examples $ []
          :schema $ quote $ Fn Number (-> FfiTask) (:features :io :state)
        'storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def storage-file
            if (empty? calcit-dirname) (:storage-file config/site)
              str calcit-dirname |/ $ :storage-file config/site
          :examples $ []
          :schema $ quote String
        'sync-client! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-client! (sid reel)
            when (identical? reel @*reader-reel)
              match
                get
                  :sessions $ :db reel
                  , sid
                (:none) (swap! *client-caches dissoc sid)
                (:some session)
                  let
                      next $ twig-container (:db reel) session $ :records reel
                      changes $ changes-for (get @*client-caches sid) next
                    when
                      not $ empty? changes
                      match
                        wss-send! sid $ format-cirru-edn $ :: :patch changes
                        (:accepted) (swap! *client-caches assoc sid next)
                        (:backpressured) (reset! *sync-pending? true)
                        (:closed) (swap! *client-caches dissoc sid)
                        (:too-large) (eprintln |Patch-exceeds-WebSocket-message-limit sid)
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number (ReelState schema/Db) (-> Unit) (:features :io :state)
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            wss-each! $ fn (sid) (sync-client! sid reel)
            , &unit
          :examples $ []
          :schema $ quote $ Fn (ReelState schema/Db) (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require (app.schema :as schema)
            app.updater :refer $ updater
            cumulo-reel.core :refer $ ReelState reel-reducer
            app.config :as config
            app.twig.container :refer $ twig-container
            recollect.diff :refer $ diff-twig
            wss.core :refer $ wss-serve! wss-send! wss-each!
            recollect.twig :refer $ clear-twig-caches!
            app.$meta :refer $ calcit-dirname
            calcit.std.fs :refer $ path-exists? check-write-file!
            calcit.std.time :refer $ set-interval!
            calcit.std.date :refer $ get-time! get-timestamp extract-time
            calcit.std.path :refer $ join-path
    'app.style $ %{} 'FileEntry
      :defs $ {} $ 'button
        %{} 'CodeEntry (:doc |)
          :code $ quote $ def button
            merge ui/button $ {} (:font-family ui/font-fancy)
              :background-color $ hsl 2 20 80
              :outline :none
              :width :auto
              :min-width 40
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.style
          :require (respo-ui.core :as ui)
            respo-ui.core :refer $ hsl
    'app.twig.container $ %{} 'FileEntry
      :defs $ {} $ 'twig-container
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session records)
            let
                maybe-user $ match (:user-id session)
                  (:none) None
                  (:some id)
                    get (:users db) id
                user-view $ .map maybe-user $ fn (user) (twig-user user)
                route $ :router session
                route-view $ .map maybe-user $ fn (user)
                  schema/RouterView :name (:name route) :data $ schema/ChatroomData :users
                    if
                      = :chatroom $ :name route
                      filter-map-kv (:users db)
                        fn (id member)
                          MapEntryDecision :keep id $ twig-user member
                      {}
                    , :messages $ if
                      = :chatroom $ :name route
                      :messages db
                      {}
              schema/Store :logged-in? (.some? maybe-user) :session session :reel-length (.len records) :user user-view :router route-view :count-sessions $ .len $ :sessions db
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/Session (List HistoryEntry) (-> schema/Store) (:generics HistoryEntry)
          :tests $ [] $ %{} 'TestEntry (:name |projection-never-exposes-account-passwords)
            :code $ quote $ let
                user $ schema/User :id |u :name |Ada :nickname (Some |Ada) :avatar None :password |hash
                session $ assoc (assoc schema/session :id 7) :user-id $ Some |u
                db $ assoc
                  assoc schema/database :users $ {} $ |u user
                  , :sessions $ {} (7 session)
                store $ twig-container db session $ []
                expected $ schema/UserView :id |u :name |Ada :nickname (Some |Ada) :avatar None
                route $ .unwrap $ :router store
              assert= true $ :logged-in? store
              assert= 1 $ :count-sessions store
              assert= expected $ .unwrap $ :user store
              assert= expected $ .unwrap $ get
                :users $ :data route
                , |u
            :tags $ #{} :migration :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.container
          :require (app.schema :as schema)
            app.twig.user :refer $ twig-user
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user)
            schema/UserView :id (:id user) :name (:name user) :nickname (:nickname user) :avatar $ :avatar user
          :examples $ []
          :schema $ quote $ Fn schema/User (-> schema/UserView)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.user
          :require $ app.schema :as schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db sid op-id op-time)
              (:session/disconnect) (session/disconnect db sid op-id op-time)
              (:session/remove-message id) (session/remove-message db id sid op-id op-time)
              (:user/log-in credentials) (user/log-in db credentials sid op-id op-time)
              (:user/sign-up credentials) (user/sign-up db credentials sid op-id op-time)
              (:user/log-out) (user/log-out db sid op-id op-time)
              (:router/change route) (router/change db route sid op-id op-time)
              (:states cursor state) db
              (:effect/connect) db
              (:reel/reset) db
              (:reel/merge) db
              (:effect/persist) db
              (:message/send text) (message/send db text sid op-id op-time)
              (:message/clear) (message/clear db sid op-id op-time)
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/Op Number String Number (-> schema/Db)
          :tests $ []
            %{} 'TestEntry (:name |signup-login-logout-and-private-password)
              :code $ quote $ let
                  connected $ updater schema/database (schema/Op :session/connect) 7 |connect 1
                  registered $ updater connected
                    schema/decode-op $ :: :user/sign-up $ [] |Ada |secret
                    , 7 |u 2
                  logged-out $ updater registered (schema/Op :user/log-out) 7 |logout 3
                  wrong $ updater logged-out
                    schema/decode-op $ :: :user/log-in $ [] |Ada |wrong
                    , 7 |wrong 4
                  logged-in $ updater wrong
                    schema/decode-op $ :: :user/log-in $ [] |Ada |secret
                    , 7 |login 5
                assert= (Some |u)
                  :user-id $ .unwrap $ get (:sessions registered) 7
                assert= None $ :user-id $ .unwrap
                  get (:sessions logged-out) 7
                assert= None $ :user-id $ .unwrap
                  get (:sessions wrong) 7
                assert= 1 $ .len $ :messages
                  .unwrap $ get (:sessions wrong) 7
                assert= (Some |u)
                  :user-id $ .unwrap $ get (:sessions logged-in) 7
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |chat-message-clear-and-session-lifecycle)
              :code $ quote $ let
                  connected $ updater schema/database (schema/Op :session/connect) 7 |connect 1
                  registered $ updater connected
                    schema/decode-op $ :: :user/sign-up $ [] |Ada |secret
                    , 7 |u 2
                  sent $ updater registered (schema/Op :message/send "|hello 🌸") 7 |m 1000
                  message $ .unwrap $ get (:messages sent) |m
                  cleared $ updater sent (schema/Op :message/clear) 7 |clear 1001
                  disconnected $ updater cleared (schema/Op :session/disconnect) 7 |disconnect 1002
                assert= "|hello 🌸" $ :text message
                assert= 1000 $ :time message
                assert= (Some |u) (:user-id message)
                assert= ({}) (:messages cleared)
                assert= ({}) (:sessions disconnected)
              :tags $ #{} :migration :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.message :as message) (app.schema :as schema)
    'app.updater.message $ %{} 'FileEntry
      :defs $ {}
        'clear $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear (db sid op-id op-time)
            assoc db :messages $ {}
          :examples $ []
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'send $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn send (db text sid op-id op-time)
            match
              get (:sessions db) sid
              (:some session)
                assoc db :messages $ assoc (:messages db) op-id $ schema/ChatMessage :id op-id :text text :time op-time :user-id (:user-id session)
              (:none) db
          :examples $ []
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.message
          :require $ app.schema :as schema
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db route sid op-id op-time)
            session/update-session db sid $ fn (current) (assoc current :router route)
          :examples $ []
          :schema $ quote $ Fn app.schema/Db app.schema/Router Number String Number (-> app.schema/Db)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
          :require $ app.updater.session :as session
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'add-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-message (db sid id text)
            update-session db sid $ fn (session)
              assoc session :messages $ assoc (:messages session) id $ schema/Message :id id :text text
          :examples $ []
          :schema $ quote $ Fn schema/Db Number String String (-> schema/Db)
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db sid op-id op-time)
            assoc db :sessions $ assoc (:sessions db) sid $ assoc schema/session :id sid
          :examples $ []
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db sid op-id op-time)
            assoc db :sessions $ dissoc (:sessions db) sid
          :examples $ []
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db message-id sid op-id op-time)
            update-session db sid $ fn (session)
              assoc session :messages $ dissoc (:messages session) message-id
          :examples $ []
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db)
        'update-session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-session (db sid f)
            match
              get (:sessions db) sid
              (:some session)
                assoc db :sessions $ assoc (:sessions db) sid $ f session
              (:none) db
          :examples $ []
          :schema $ quote $ Fn schema/Db Number
            Fn schema/Session $ -> schema/Session
            -> schema/Db
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'find-user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-user (db username)
            find
              map-list-kv (:users db)
                fn (id user) user
              fn (user)
                = username $ :name user
          :examples $ []
          :schema $ quote $ Fn schema/Db String
            -> $ Option schema/User
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db credentials sid op-id op-time)
            let
                username $ :username credentials
                password $ :password credentials
              match (find-user db username)
                (:some user)
                  if
                    = (md5 password) (:password user)
                    session/update-session db sid $ fn (current)
                      assoc current :user-id $ Some $ :id user
                    session/add-message db sid op-id $ str "|Wrong password for " username
                (:none)
                  session/add-message db sid op-id $ str "|No user named: " username
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/Credentials Number String Number (-> schema/Db)
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db sid op-id op-time)
            session/update-session db sid $ fn (current) (assoc current :user-id None)
          :examples $ []
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db credentials sid op-id op-time)
            let
                username $ :username credentials
                password $ :password credentials
              match (find-user db username)
                (:some user)
                  session/add-message db sid op-id $ str "|Name is taken: " username
                (:none)
                  let
                      new-user $ schema/User :id op-id :name username :nickname (Some username) :avatar None :password $ md5 password
                      next-db $ assoc db :users $ assoc (:users db) op-id new-user
                    session/update-session next-db sid $ fn (current)
                      assoc current :user-id $ Some op-id
          :examples $ []
          :schema $ quote $ Fn schema/Db schema/Credentials Number String Number (-> schema/Db)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require (app.schema :as schema) (app.updater.session :as session)
            calcit.std.hash :refer $ md5
