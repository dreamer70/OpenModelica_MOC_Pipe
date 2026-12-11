model DelayTestSample "DelayTest + time-event trick to cap solver step at dtMax"
  extends DelayTest;
  parameter Real dtMax = tau/4;
  Boolean tick(start=false);
equation
  when sample(0, dtMax) then
    tick = not pre(tick);
  end when;
end DelayTestSample;
