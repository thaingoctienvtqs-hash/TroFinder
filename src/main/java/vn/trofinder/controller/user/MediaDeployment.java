package vn.trofinder.controller.user;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import vn.trofinder.model.bo.user.RoomImageStore;

@WebListener
public final class MediaDeployment implements ServletContextListener {
    @Override
    public void contextInitialized(ServletContextEvent event) {
        RoomImageStore.registerWebDeployment(event.getServletContext().getRealPath("/"));
    }
}
