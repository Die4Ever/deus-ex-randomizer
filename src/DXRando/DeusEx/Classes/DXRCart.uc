class #var(injectsprefix)Cart injects #var(prefix)Cart;

//If you pick up a cart shortly after pushing it, it will get stuck
//in an unrollable state when bJustPushed gets stuck as True
function Tick(float deltaTime)
{
    local float pushTimerBefore;

    pushTimerBefore = pushTimer;
    Super.Tick(deltaTime);

    if (bJustPushed && pushTimerBefore==pushTimer)
    {
        //If the timer didn't decrement during the tick, decrement it anyway
        //this ensures that bJustPushed always expires
        if (pushTimer > 0)
            pushTimer -= deltaTime;
        else
            bJustPushed = False;
    }
}
