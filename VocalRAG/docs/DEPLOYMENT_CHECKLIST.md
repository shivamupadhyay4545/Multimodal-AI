# ✅ Deployment Checklist

Track your progress getting the system up and running!

## Pre-Deployment

### Requirements
- [ ] Docker installed (`docker --version`)
- [ ] Docker Compose installed (`docker-compose --version`)
- [ ] OpenAI API key obtained
- [ ] At least 4GB free RAM
- [ ] At least 10GB free disk space

## Configuration

### Step 1: Environment Setup
- [ ] Navigated to project directory
- [ ] Created `.env` file from `.env.example`
- [ ] Added OpenAI API key to `.env`
- [ ] Verified `.env` file format

### Step 2: TTS Models
- [ ] Ran `cd tts-service`
- [ ] Ran `python3 download_models.py`
- [ ] Verified models downloaded to `models/voices/`
- [ ] Files exist:
  - [ ] `en_US-amy-medium.onnx`
  - [ ] `en_US-amy-medium.onnx.json`

## Build & Deploy

### Step 3: Docker Build
- [ ] Ran `docker-compose build`
- [ ] Build completed without errors
- [ ] All 4 services built:
  - [ ] asr-service
  - [ ] tts-service
  - [ ] orchestrator
  - [ ] frontend

### Step 4: Start Services
- [ ] Ran `docker-compose up -d`
- [ ] All services started
- [ ] Checked status: `docker-compose ps`
- [ ] All services show "Up"

### Step 5: Health Checks
- [ ] Frontend: http://localhost:3000 (loads)
- [ ] Orchestrator: http://localhost:8081 (returns {"status": "..."})
- [ ] ASR: http://localhost:8001 (returns {"status": "..."})
- [ ] TTS: http://localhost:8000 (returns {"status": "..."})
- [ ] MongoDB: Port 27017 open

## Testing

### Step 6: Basic Functionality
- [ ] Opened http://localhost:3000
- [ ] Login page loads
- [ ] Can enter username
- [ ] Login button works
- [ ] Redirected to main app

### Step 7: PDF Upload
- [ ] Can select PDF file
- [ ] Upload button works
- [ ] PDF processes successfully
- [ ] Document appears in list
- [ ] No errors in console

### Step 8: Voice Query
- [ ] Can click record button
- [ ] Browser asks for microphone permission
- [ ] Microphone permission granted
- [ ] Recording indicator shows
- [ ] Can speak question
- [ ] Can stop recording
- [ ] Processing message shows

### Step 9: Response
- [ ] Query text appears
- [ ] Answer text appears
- [ ] Audio player shows
- [ ] Can play audio
- [ ] Audio sounds clear
- [ ] Answer is relevant

## Verification

### Step 10: Check Logs
- [ ] Ran `docker-compose logs -f`
- [ ] No error messages in logs
- [ ] Services responding normally
- [ ] MongoDB connections successful
- [ ] API calls completing

### Step 11: Resource Usage
- [ ] Checked: `docker stats`
- [ ] Memory usage acceptable (<4GB total)
- [ ] CPU usage normal (<50% idle)
- [ ] No services crashing
- [ ] No OOM errors

## Post-Deployment

### Step 12: Customization (Optional)
- [ ] Read customization section in README.md
- [ ] Considered changing:
  - [ ] Voice model
  - [ ] Chunk size
  - [ ] Top-k retrieval
  - [ ] ChatGPT model
- [ ] Made desired changes
- [ ] Tested changes work

### Step 13: Documentation
- [ ] Read START_HERE.md
- [ ] Read QUICKSTART.md
- [ ] Skimmed README.md
- [ ] Reviewed ARCHITECTURE.md
- [ ] Bookmarked troubleshooting section

## Troubleshooting

If any step fails, check:

### Common Issues

**Docker won't start**
```bash
# Check Docker daemon
sudo systemctl status docker
sudo systemctl start docker
```

**Build fails**
```bash
# Clean rebuild
docker-compose down -v
docker-compose build --no-cache
docker-compose up -d
```

**Services crash**
```bash
# Check logs
docker-compose logs <service-name>

# Common fixes:
# - Check .env file
# - Verify ports not in use
# - Ensure enough resources
```

**Microphone doesn't work**
- Try Chrome/Firefox
- Check browser permissions
- Use HTTPS if available
- Test with simple recording app first

**No response from query**
- Ensure PDF uploaded first
- Check OpenAI API key valid
- Verify API has credits
- Check orchestrator logs

**Poor audio quality**
- Check microphone input level
- Speak clearly and slowly
- Reduce background noise
- Try different microphone

## Production Readiness

### Security Checklist (For Production)
- [ ] Change to password authentication
- [ ] Add JWT tokens
- [ ] Enable HTTPS/TLS
- [ ] Add rate limiting
- [ ] Validate all inputs
- [ ] Configure CORS properly
- [ ] Add MongoDB authentication
- [ ] Use secrets manager for API keys
- [ ] Set up logging
- [ ] Configure monitoring
- [ ] Implement backups
- [ ] Add health check endpoints
- [ ] Configure firewall rules

### Performance Checklist
- [ ] Add caching (Redis)
- [ ] Configure CDN for frontend
- [ ] Optimize database queries
- [ ] Add database indexes
- [ ] Consider GPU for Whisper
- [ ] Implement load balancing
- [ ] Set up auto-scaling
- [ ] Optimize Docker images
- [ ] Add connection pooling
- [ ] Configure rate limiting

### Monitoring Checklist
- [ ] Set up logging (ELK/Loki)
- [ ] Add metrics (Prometheus)
- [ ] Create dashboards (Grafana)
- [ ] Configure alerts
- [ ] Track error rates
- [ ] Monitor response times
- [ ] Track resource usage
- [ ] Set up uptime monitoring
- [ ] Add user analytics
- [ ] Implement audit logs

## Success Criteria

Your system is working if:

✅ All services start without errors  
✅ Frontend loads at localhost:3000  
✅ Can login with username  
✅ Can upload PDF successfully  
✅ Can record voice question  
✅ Receives transcribed text  
✅ Gets relevant answer  
✅ Hears spoken response  
✅ No errors in logs  
✅ System is stable  

## Next Steps

After successful deployment:

1. **Customize** - Adjust settings to your needs
2. **Experiment** - Try different documents and questions
3. **Extend** - Add new features from roadmap
4. **Scale** - Deploy to cloud if needed
5. **Share** - Show others what you built!

## Notes

**Deployment Date**: _______________  
**Deployment Time**: _______________  
**Any Issues**: ______________________  
**Customizations Made**: ______________  
**Next Planned Changes**: _____________  

---

## Final Check

Before marking complete, verify:

- [ ] System runs without manual intervention
- [ ] All features work as documented
- [ ] No error messages in logs
- [ ] Performance is acceptable
- [ ] Documentation makes sense
- [ ] Can stop/start system reliably

---

**Status**: 
- [ ] In Progress
- [ ] Complete - Development
- [ ] Complete - Production Ready

**Completed By**: _______________  
**Date**: _______________

---

🎉 **Congratulations on your successful deployment!**
