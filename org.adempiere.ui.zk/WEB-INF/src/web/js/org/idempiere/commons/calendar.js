zk.afterLoad('calendar', function() {
    // The calendar package can finish loading without some widget classes
    // (for example when the browser fails while defining them). Skip the
    // overrides for missing classes instead of throwing a TypeError.
    function overrideIfPresent(cls, method, fn) {
      if (typeof cls === "undefined" || cls == null || cls.prototype == null) {
        return;
      }
      zk.override(cls.prototype, method, fn);
    }

    overrideIfPresent(calendar.Event, "calculate_", function() {
      if (typeof this.event === "undefined" || this.event == null) {
        return;
      }
      this.$calculate_.apply(this, arguments);
    });

    overrideIfPresent(calendar.Event, "unbind_", function() {
      let node = this.$n();
      if (typeof node === "undefined") {
        return;
      }
      if (typeof this.$unbind_ === "undefined") {
        return;
      }
      this.$unbind_.apply(this, arguments);
    });

    overrideIfPresent(calendar.CalendarsMonth, "onSize", function() {
      let cmp = this.$n();
      if (typeof cmp === "undefined" || cmp == null) {
        return;
      }
      this.$onSize.apply(this, arguments);
    });

    overrideIfPresent(calendar.CalendarsDefault, "onSize", function() {
      let cmp = this.$n();
      if (typeof cmp === "undefined" || cmp == null) {
        return;
      }
      this.$onSize.apply(this, arguments);
    });
});
